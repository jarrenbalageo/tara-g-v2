<?php

namespace App\Services;

use App\Models\Destination;
use App\Models\LeaderboardPeriod;
use App\Models\PointEvent;
use App\Models\User;
use App\Models\UserCheckin;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class TrackRecordService
{
    /**
     * @param  array{destination_id: string, logged_at?: string|null, idempotency_key: string}  $data
     */
    public function logManual(User $user, array $data): UserCheckin
    {
        return DB::transaction(function () use ($user, $data) {
            $existing = $this->existing($user, $data['idempotency_key']);
            if ($existing !== null) {
                return $existing;
            }
            $destination = $this->verifiedDestination($data['destination_id']);

            return UserCheckin::create([
                'user_id' => $user->id,
                'destination_id' => $destination->id,
                'trail_id' => $destination->mainTrail?->id,
                'method' => 'manual',
                'verification_status' => 'not_required',
                'logged_at' => isset($data['logged_at']) ? Carbon::parse($data['logged_at']) : now(),
                'uploaded_at' => now(),
                'claim_radius_m' => $destination->claim_radius_m,
                'awarded_points' => 0,
                'idempotency_key' => $data['idempotency_key'],
            ]);
        });
    }

    /**
     * @param  array<string, mixed>  $data
     */
    public function submitGps(User $user, array $data): UserCheckin
    {
        return DB::transaction(function () use ($user, $data) {
            $existing = $this->existing($user, $data['idempotency_key']);
            if ($existing !== null) {
                return $existing;
            }

            $destination = $this->verifiedDestination($data['destination_id']);
            $trail = $destination->mainTrail;
            $uploadedAt = now();
            $gpsFixAt = Carbon::parse($data['gps_fix_at']);
            $deviceAt = isset($data['device_at']) ? Carbon::parse($data['device_at']) : $gpsFixAt;
            $loggedAt = isset($data['logged_at']) ? Carbon::parse($data['logged_at']) : $gpsFixAt;
            $distance = $this->distanceM($destination, (float) $data['latitude'], (float) $data['longitude']);
            $claimRadius = (int) $destination->claim_radius_m;

            [$status, $code] = $this->evaluate($data, $distance, $claimRadius, $gpsFixAt, $deviceAt, $uploadedAt);

            $checkin = UserCheckin::create([
                'user_id' => $user->id,
                'destination_id' => $destination->id,
                'trail_id' => $trail?->id,
                'method' => 'gps',
                'verification_status' => $status,
                'logged_at' => $loggedAt,
                'verified_at' => $status === 'verified' ? $uploadedAt : null,
                'uploaded_at' => $uploadedAt,
                'distance_m' => round($distance, 2),
                'claim_radius_m' => $claimRadius,
                'awarded_points' => 0,
                'idempotency_key' => $data['idempotency_key'],
                'rejection_code' => $status === 'rejected' ? $code : null,
                'review_reason' => $status === 'needs_review' ? $code : null,
            ]);

            $checkin->evidence()->create([
                'latitude' => $data['latitude'],
                'longitude' => $data['longitude'],
                'accuracy_m' => $data['accuracy_m'],
                'captured_at' => $gpsFixAt,
                'device_at' => $deviceAt,
                'uploaded_at' => $uploadedAt,
                'is_mock' => (bool) ($data['is_mock'] ?? false),
                'device_compromised' => (bool) ($data['device_compromised'] ?? false),
                'fix_count' => (int) ($data['fix_count'] ?? 1),
                'dwell_seconds' => (int) ($data['dwell_seconds'] ?? 0),
                'expires_at' => $uploadedAt->copy()->addYear(),
            ]);

            if ($status === 'verified') {
                $this->award($checkin, $destination, $loggedAt);
            }

            return $checkin->fresh(['evidence']);
        });
    }

    public function approve(User $admin, UserCheckin $checkin): UserCheckin
    {
        return DB::transaction(function () use ($admin, $checkin) {
            $checkin = $this->needsReviewOrFail($checkin);
            $destination = $this->verifiedDestination($checkin->destination_id);
            $checkin->update([
                'verification_status' => 'verified',
                'verified_at' => now(),
                'review_reason' => null,
                'reviewed_at' => now(),
                'reviewed_by_user_id' => $admin->id,
            ]);
            $this->award($checkin, $destination, Carbon::parse($checkin->logged_at));

            return $checkin->fresh();
        });
    }

    public function reject(User $admin, UserCheckin $checkin, string $reason): UserCheckin
    {
        return DB::transaction(function () use ($admin, $checkin, $reason) {
            $checkin = $this->needsReviewOrFail($checkin);
            $checkin->update([
                'verification_status' => 'rejected',
                'awarded_points' => 0,
                'rejection_code' => $reason,
                'review_reason' => $reason,
                'reviewed_at' => now(),
                'reviewed_by_user_id' => $admin->id,
            ]);

            return $checkin->fresh();
        });
    }

    /**
     * @return array{verified_count: int, manual_count: int, current_month_points: int, total_points: int}
     */
    public function stats(User $user): array
    {
        $currentMonth = now()->startOfMonth()->toDateString();

        return [
            'verified_count' => UserCheckin::where('user_id', $user->id)->where('verification_status', 'verified')->count(),
            'manual_count' => UserCheckin::where('user_id', $user->id)->where('method', 'manual')->count(),
            'current_month_points' => (int) PointEvent::where('user_id', $user->id)->where('event_type', 'award')->whereDate('award_month', $currentMonth)->sum('points'),
            'total_points' => (int) PointEvent::where('user_id', $user->id)->where('event_type', 'award')->sum('points'),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    public static function present(UserCheckin $checkin): array
    {
        return [
            'id' => $checkin->id,
            'destination_id' => $checkin->destination_id,
            'destination_name' => $checkin->destination?->name,
            'trail_id' => $checkin->trail_id,
            'method' => $checkin->method,
            'verification_status' => $checkin->verification_status,
            'logged_at' => $checkin->logged_at?->toIso8601String(),
            'verified_at' => $checkin->verified_at?->toIso8601String(),
            'uploaded_at' => $checkin->uploaded_at?->toIso8601String(),
            'distance_m' => $checkin->distance_m,
            'claim_radius_m' => $checkin->claim_radius_m,
            'awarded_points' => (int) $checkin->awarded_points,
            'rejection_code' => $checkin->rejection_code,
            'review_reason' => $checkin->review_reason,
        ];
    }

    private function existing(User $user, string $idempotencyKey): ?UserCheckin
    {
        return UserCheckin::where('user_id', $user->id)->where('idempotency_key', $idempotencyKey)->first();
    }

    private function verifiedDestination(string $id): Destination
    {
        return Destination::where('status', 'verified')->with('mainTrail')->findOrFail($id);
    }

    private function distanceM(Destination $destination, float $latitude, float $longitude): float
    {
        $row = DB::selectOne(
            'SELECT ST_Distance(location::geography, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography) AS d FROM destinations WHERE id = ?',
            [$longitude, $latitude, $destination->id],
        );

        return (float) $row->d;
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array{0: string, 1: string|null}
     */
    private function evaluate(array $data, float $distance, int $claimRadius, Carbon $gpsFixAt, Carbon $deviceAt, Carbon $uploadedAt): array
    {
        if ((bool) ($data['is_mock'] ?? false)) {
            return ['rejected', 'mock_location'];
        }
        if ((float) $data['accuracy_m'] > 50) {
            return ['rejected', 'poor_accuracy'];
        }
        if ($distance > $claimRadius) {
            return ['rejected', 'outside_radius'];
        }
        if ((int) ($data['fix_count'] ?? 1) < 2 && (int) ($data['dwell_seconds'] ?? 0) < 120) {
            return ['rejected', 'insufficient_dwell'];
        }
        if ($uploadedAt->getTimestamp() - $gpsFixAt->getTimestamp() > 7 * 86400) {
            return ['needs_review', 'late_upload'];
        }
        $twoMinutesAfterUpload = $uploadedAt->copy()->addMinutes(2);
        if (abs($gpsFixAt->getTimestamp() - $deviceAt->getTimestamp()) > 15 * 60
            || $gpsFixAt->gt($twoMinutesAfterUpload)
            || $deviceAt->gt($twoMinutesAfterUpload)) {
            return ['needs_review', 'time_discrepancy'];
        }
        if ((bool) ($data['device_compromised'] ?? false)) {
            return ['needs_review', 'device_compromised'];
        }

        return ['verified', null];
    }

    private function award(UserCheckin $checkin, Destination $destination, Carbon $scoringAt): void
    {
        $base = match ($destination->difficulty) {
            'major' => 200,
            'technical' => 300,
            default => 100,
        };

        if ($this->trailStatusOn($destination, Carbon::parse($checkin->logged_at)) === 'closed') {
            $checkin->update(['awarded_points' => 0, 'rejection_code' => 'closed_trail']);

            return;
        }

        $awardMonth = $scoringAt->copy()->startOfMonth();
        $alreadyScored = PointEvent::where('user_id', $checkin->user_id)
            ->where('destination_id', $destination->id)
            ->where('event_type', 'award')
            ->whereDate('award_month', $awardMonth->toDateString())
            ->exists();
        if ($alreadyScored) {
            $checkin->update(['awarded_points' => 0, 'rejection_code' => 'monthly_repeat']);

            return;
        }

        $period = LeaderboardPeriod::monthFor($scoringAt);
        PointEvent::create([
            'user_id' => $checkin->user_id,
            'destination_id' => $destination->id,
            'checkin_id' => $checkin->id,
            'period_id' => $period->id,
            'award_month' => $awardMonth->toDateString(),
            'event_type' => 'award',
            'points' => $base,
        ]);
        $checkin->update(['awarded_points' => $base, 'rejection_code' => null]);
    }

    private function trailStatusOn(Destination $destination, Carbon $at): string
    {
        $trail = $destination->mainTrail;
        if ($trail === null) {
            return 'unknown';
        }

        $date = $at->toDateString();
        $event = DB::table('destination_trail_status_events')
            ->where('trail_id', $trail->id)
            ->whereDate('effective_from', '<=', $date)
            ->where(fn ($q) => $q->whereNull('effective_to')->orWhereDate('effective_to', '>=', $date))
            ->orderByDesc('checked_at')
            ->first();

        $status = $event?->access_status ?? $trail->access_status;
        $checkedAt = $event?->checked_at ?? $trail->access_status_checked_at;
        if ($checkedAt === null || Carbon::parse($checkedAt)->lt($at->copy()->subDays(90))) {
            return 'unknown';
        }

        return in_array($status, ['open', 'closed', 'unknown'], true) ? $status : 'unknown';
    }

    private function needsReviewOrFail(UserCheckin $checkin): UserCheckin
    {
        if ($checkin->verification_status !== 'needs_review') {
            abort(409, 'Check-in is not awaiting review.');
        }

        return $checkin->fresh();
    }
}
