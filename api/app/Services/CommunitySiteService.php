<?php

namespace App\Services;

use App\Exceptions\CommunitySiteDomainException;
use App\Jobs\ParseSubmissionGpxJob;
use App\Models\Destination;
use App\Models\DestinationSubmission;
use App\Models\SubmissionModerationEvent;
use App\Models\SubmissionVerification;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CommunitySiteService
{
    public const DUPLICATE_RADIUS_M = 300;

    public const ELIGIBLE_VERIFIED_VISITS = 3;

    /** Matches the default destination claim radius. */
    public const VERIFICATION_RADIUS_M = 100;

    public const REGIONS = [
        'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
        'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
        'Region VII', 'Region VIII', 'Region IX', 'Region X',
        'Region XI', 'Region XII', 'Region XIII', 'BARMM',
    ];

    public const CATEGORIES = ['peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark'];

    /**
     * Find matching-category destinations and active submissions within 300 m.
     *
     * @return array{destinations: list<array<string, mixed>>, submissions: list<array<string, mixed>>}
     */
    public function nearbyCandidates(
        float $lat,
        float $lng,
        string $category,
        ?string $excludeSubmissionId = null,
        ?User $viewer = null,
    ): array {
        $destinations = DB::select(
            'SELECT id, name, slug, category, region,
                    ROUND(ST_Distance(location, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography)::numeric, 2) AS distance_m
             FROM destinations
             WHERE deleted_at IS NULL
               AND category = ?
               AND ST_DWithin(location, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography, ?)
             ORDER BY distance_m ASC
             LIMIT 10',
            [$lng, $lat, $category, $lng, $lat, self::DUPLICATE_RADIUS_M],
        );

        $subSql = "SELECT id, name, category, region, status,
                          ROUND(ST_Distance(location, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography)::numeric, 2) AS distance_m
                   FROM destination_submissions
                   WHERE status IN ('pending', 'in_review')
                     AND category = ?
                     AND ST_DWithin(location, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography, ?)";
        $subParams = [$lng, $lat, $category, $lng, $lat, self::DUPLICATE_RADIUS_M];
        if ($excludeSubmissionId !== null) {
            $subSql .= ' AND id <> ?';
            $subParams[] = $excludeSubmissionId;
        }
        // Unapproved submissions are private: only their submitter and moderators see them here.
        if ($viewer === null) {
            $subSql .= ' AND FALSE';
        } elseif (! $viewer->is_admin) {
            $subSql .= ' AND submitted_by_user_id = ?';
            $subParams[] = $viewer->id;
        }
        $subSql .= ' ORDER BY distance_m ASC LIMIT 10';
        $submissions = DB::select($subSql, $subParams);

        return [
            'destinations' => array_map(fn ($r) => [
                'id' => $r->id,
                'name' => $r->name,
                'slug' => $r->slug,
                'category' => $r->category,
                'region' => $r->region,
                'distance_m' => (float) $r->distance_m,
            ], $destinations),
            'submissions' => array_map(fn ($r) => [
                'id' => $r->id,
                'name' => $r->name,
                'category' => $r->category,
                'region' => $r->region,
                'status' => $r->status,
                'distance_m' => (float) $r->distance_m,
            ], $submissions),
        ];
    }

    /** @param array<string, mixed> $data */
    public function create(User $user, array $data, ?UploadedFile $gpx = null): DestinationSubmission
    {
        $idempotencyKey = $data['idempotency_key'] ?? null;
        if ($idempotencyKey !== null) {
            $existing = DestinationSubmission::where('submitted_by_user_id', $user->id)
                ->where('idempotency_key', $idempotencyKey)
                ->first();
            if ($existing !== null) {
                return $existing;
            }
        }

        $lat = (float) $data['latitude'];
        $lng = (float) $data['longitude'];
        $nearby = $this->nearbyCandidates($lat, $lng, $data['category']);
        $possibleDuplicateId = $nearby['destinations'][0]['id'] ?? null;

        $gpxPath = null;
        $gpxStatus = null;
        if ($gpx !== null) {
            $gpxPath = $gpx->store('community-gpx', 'local');
            $gpxStatus = 'pending';
        }

        try {
            $submission = DB::transaction(function () use ($user, $data, $lat, $lng, $possibleDuplicateId, $gpxPath, $gpxStatus, $idempotencyKey) {
                $id = Str::uuid()->toString();
                DB::insert(
                    'INSERT INTO destination_submissions (
                    id, submitted_by_user_id, name, category, region, province, municipality,
                    location, elevation_m, notes, difficulty, registration_required,
                    registration_note, guide_required, fees_text, access_status,
                    access_status_source_url, access_status_checked_at,
                    gpx_path, gpx_status, status, possible_duplicate_destination_id, idempotency_key
                 ) VALUES (
                    ?, ?, ?, ?, ?, ?, ?,
                    ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography,
                    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
                 )',
                    [
                        $id,
                        $user->id,
                        $data['name'],
                        $data['category'],
                        $data['region'],
                        $data['province'] ?? null,
                        $data['municipality'] ?? null,
                        $lng,
                        $lat,
                        $data['elevation_m'] ?? null,
                        $data['notes'] ?? null,
                        $data['difficulty'] ?? null,
                        $data['registration_required'] ?? null,
                        $data['registration_note'] ?? null,
                        $data['guide_required'] ?? null,
                        $data['fees_text'] ?? null,
                        $data['access_status'] ?? null,
                        $data['access_status_source_url'] ?? null,
                        isset($data['access_status_checked_at'])
                            ? CarbonImmutable::parse($data['access_status_checked_at'])->setTimezone('UTC')->toIso8601String()
                            : null,
                        $gpxPath,
                        $gpxStatus,
                        'pending',
                        $possibleDuplicateId,
                        $idempotencyKey,
                    ],
                );

                return DestinationSubmission::whereKey($id)->firstOrFail();
            });
        } catch (UniqueConstraintViolationException $error) {
            // A concurrent retry with the same key won the insert.
            $existing = $idempotencyKey === null ? null : DestinationSubmission::where('submitted_by_user_id', $user->id)
                ->where('idempotency_key', $idempotencyKey)
                ->first();
            if ($existing === null) {
                throw $error;
            }

            return $existing;
        }

        if ($gpxPath !== null) {
            ParseSubmissionGpxJob::dispatch($submission->id);
        }

        return $submission->fresh();
    }

    public function withdraw(User $user, DestinationSubmission $submission, string $reason = 'Withdrawn by submitter'): DestinationSubmission
    {
        return DB::transaction(function () use ($user, $submission, $reason) {
            $locked = DestinationSubmission::whereKey($submission->id)->lockForUpdate()->firstOrFail();
            if ($locked->submitted_by_user_id !== $user->id) {
                $this->fail('forbidden', 'Only the submitter can withdraw this submission.', 403);
            }
            if ($locked->status !== 'pending') {
                $this->fail('invalid_transition', 'Only pending submissions can be withdrawn.', 409);
            }

            $from = $locked->status;
            $locked->status = 'withdrawn';
            $locked->decided_at = CarbonImmutable::now('UTC');
            $locked->save();

            $this->recordEvent($locked, $user, $from, 'withdrawn', $reason);

            return $locked;
        });
    }

    public function recordVerification(
        User $user,
        DestinationSubmission $submission,
        float $lat,
        float $lng,
        float $accuracyM,
        bool $isMock = false,
    ): SubmissionVerification {
        if ($submission->submitted_by_user_id === $user->id) {
            $this->fail('forbidden', 'You cannot verify your own submission.', 403);
        }
        if ($isMock) {
            $this->fail('mock_location', 'Mock locations cannot verify a submission.', 422);
        }
        if ($accuracyM > 50) {
            $this->fail('poor_accuracy', 'GPS accuracy is too poor to verify this submission.', 422);
        }
        if (! in_array($submission->status, ['pending', 'in_review'], true)) {
            $this->fail('invalid_transition', 'This submission is no longer accepting verifications.', 409);
        }

        $distRow = DB::selectOne(
            'SELECT ROUND(ST_Distance(location, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography)::numeric, 2) AS distance_m
             FROM destination_submissions WHERE id = ?',
            [$lng, $lat, $submission->id],
        );
        $distanceM = (float) ($distRow->distance_m ?? 0);

        $existing = SubmissionVerification::where('submission_id', $submission->id)
            ->where('user_id', $user->id)
            ->first();
        if ($existing !== null) {
            return $existing;
        }
        if ($distanceM > self::VERIFICATION_RADIUS_M) {
            $this->fail('outside_radius', 'You are too far from this site to verify it.', 422);
        }

        $id = Str::uuid()->toString();
        DB::insert(
            'INSERT INTO submission_verifications (id, submission_id, user_id, captured_location, accuracy_m, distance_m)
             VALUES (?, ?, ?, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography, ?, ?)',
            [$id, $submission->id, $user->id, $lng, $lat, $accuracyM, $distanceM],
        );

        return SubmissionVerification::whereKey($id)->firstOrFail();
    }

    public function markInReview(User $admin, DestinationSubmission $submission, string $reason): DestinationSubmission
    {
        $this->assertAdmin($admin);

        return DB::transaction(function () use ($admin, $submission, $reason) {
            $locked = DestinationSubmission::whereKey($submission->id)->lockForUpdate()->firstOrFail();
            if (! in_array($locked->status, ['pending', 'in_review'], true)) {
                $this->fail('invalid_transition', 'This submission has already been decided.', 409);
            }
            $from = $locked->status;
            $locked->status = 'in_review';
            $locked->save();

            $this->recordEvent($locked, $admin, $from, 'in_review', $reason);

            return $locked;
        });
    }

    public function approve(User $admin, DestinationSubmission $submission, string $reason, ?string $difficultyOverride = null): DestinationSubmission
    {
        $this->assertAdmin($admin);

        return DB::transaction(function () use ($admin, $submission, $reason, $difficultyOverride) {
            $locked = DestinationSubmission::whereKey($submission->id)->lockForUpdate()->firstOrFail();
            if ($locked->status === 'approved' || $locked->promoted_destination_id !== null) {
                $this->fail('already_approved', 'This submission has already been approved.', 409);
            }
            if (! in_array($locked->status, ['pending', 'in_review'], true)) {
                $this->fail('invalid_transition', 'This submission cannot be approved.', 409);
            }

            $difficulty = $difficultyOverride ?? $locked->difficulty;
            if ($difficulty === null) {
                $this->fail('missing_difficulty', 'This submission has no difficulty. Set one when approving.', 422);
            }
            $basePoints = match ($difficulty) {
                'major' => 200,
                'technical' => 300,
                default => 100,
            };
            $slug = $this->uniqueSlug($locked->name);
            $destinationId = Str::uuid()->toString();

            DB::insert(
                'INSERT INTO destinations (
                    id, name, slug, category, difficulty, region, province, municipality,
                    location, elevation_m, base_points, source, source_ref, status,
                    created_by_user_id, verified_at
                 )
                 SELECT ?, name, ?, category, ?, region, province, municipality,
                        location, elevation_m, ?, \'community\', id::text, \'verified\',
                        submitted_by_user_id, now()
                 FROM destination_submissions
                 WHERE id = ?',
                [$destinationId, $slug, $difficulty, $basePoints, $locked->id],
            );

            $trailId = Str::uuid()->toString();
            DB::insert(
                'INSERT INTO destination_trails (
                    id, destination_id, name, path, distance_m, source, source_ref, is_main,
                    difficulty, access_status, access_status_source_url, access_status_checked_at,
                    registration_required, registration_note, guide_required, fees_text
                 )
                 SELECT ?, ?, name, gpx_parsed_path, gpx_distance_m, \'community\', id::text, true,
                        ?, COALESCE(access_status, \'unknown\'), access_status_source_url, access_status_checked_at,
                        registration_required, registration_note, guide_required, fees_text
                 FROM destination_submissions
                 WHERE id = ?',
                [$trailId, $destinationId, $difficulty, $locked->id],
            );

            $from = $locked->status;
            $locked->status = 'approved';
            $locked->promoted_destination_id = $destinationId;
            $locked->decided_at = CarbonImmutable::now('UTC');
            $locked->save();

            $this->recordEvent($locked, $admin, $from, 'approved', $reason);

            return $locked->fresh();
        });
    }

    public function reject(User $admin, DestinationSubmission $submission, string $reason): DestinationSubmission
    {
        $this->assertAdmin($admin);

        return DB::transaction(function () use ($admin, $submission, $reason) {
            $locked = DestinationSubmission::whereKey($submission->id)->lockForUpdate()->firstOrFail();
            if (! in_array($locked->status, ['pending', 'in_review'], true)) {
                $this->fail('invalid_transition', 'This submission has already been decided.', 409);
            }

            $from = $locked->status;
            $locked->status = 'rejected';
            $locked->decided_at = CarbonImmutable::now('UTC');
            $locked->save();

            $this->recordEvent($locked, $admin, $from, 'rejected', $reason);

            return $locked;
        });
    }

    /** @return Collection<int, DestinationSubmission> */
    public function mySubmissions(User $user): Collection
    {
        return DestinationSubmission::where('submitted_by_user_id', $user->id)
            ->orderByDesc('created_at')
            ->get();
    }

    /** @return Collection<int, DestinationSubmission> */
    public function adminQueue(?string $status): Collection
    {
        return DestinationSubmission::query()
            ->when($status !== null, fn ($q) => $q->where('status', $status))
            ->when($status === null, fn ($q) => $q->whereIn('status', ['pending', 'in_review']))
            ->orderBy('created_at')
            ->get();
    }

    /** @return array<string, mixed> */
    public function present(DestinationSubmission $submission): array
    {
        $coords = DB::selectOne(
            'SELECT ST_Y(location::geometry) AS lat, ST_X(location::geometry) AS lng
             FROM destination_submissions WHERE id = ?',
            [$submission->id],
        );
        $verifiedCount = $submission->verifications()->count();
        $submission->loadMissing(['possibleDuplicate']);

        return [
            'id' => $submission->id,
            'name' => $submission->name,
            'category' => $submission->category,
            'region' => $submission->region,
            'province' => $submission->province,
            'municipality' => $submission->municipality,
            'latitude' => $coords !== null ? (float) $coords->lat : null,
            'longitude' => $coords !== null ? (float) $coords->lng : null,
            'elevation_m' => $submission->elevation_m,
            'notes' => $submission->notes,
            'difficulty' => $submission->difficulty,
            'registration_required' => $submission->registration_required,
            'registration_note' => $submission->registration_note,
            'guide_required' => $submission->guide_required,
            'fees_text' => $submission->fees_text,
            'access_status' => $submission->access_status,
            'access_status_source_url' => $submission->access_status_source_url,
            'access_status_checked_at' => $submission->access_status_checked_at?->toIso8601String(),
            'gpx_status' => $submission->gpx_status,
            'gpx_error' => $submission->gpx_error,
            'gpx_distance_m' => $submission->gpx_distance_m,
            'status' => $submission->status,
            'verified_visit_count' => $verifiedCount,
            'eligible_for_review' => $verifiedCount >= self::ELIGIBLE_VERIFIED_VISITS,
            'possible_duplicate' => $submission->possibleDuplicate === null ? null : [
                'id' => $submission->possibleDuplicate->id,
                'name' => $submission->possibleDuplicate->name,
                'slug' => $submission->possibleDuplicate->slug,
            ],
            'promoted_destination_id' => $submission->promoted_destination_id,
            'created_at' => $submission->created_at?->toIso8601String(),
            'decided_at' => $submission->decided_at?->toIso8601String(),
        ];
    }

    private function recordEvent(
        DestinationSubmission $submission,
        User $actor,
        ?string $from,
        string $to,
        string $reason,
    ): void {
        SubmissionModerationEvent::create([
            'submission_id' => $submission->id,
            'actor_user_id' => $actor->id,
            'from_status' => $from,
            'to_status' => $to,
            'reason' => $reason,
            'created_at' => CarbonImmutable::now('UTC'),
        ]);
    }

    private function uniqueSlug(string $name): string
    {
        $base = Str::slug($name) ?: 'community-site';
        $slug = $base;
        $i = 2;
        while (Destination::where('slug', $slug)->whereNull('deleted_at')->exists()) {
            $slug = "{$base}-{$i}";
            $i++;
        }

        return $slug;
    }

    private function assertAdmin(User $user): void
    {
        if (! $user->is_admin) {
            $this->fail('forbidden', 'Only moderators can do that.', 403);
        }
    }

    private function fail(string $code, string $message, int $status = 409): never
    {
        throw new CommunitySiteDomainException($code, $message, $status);
    }
}
