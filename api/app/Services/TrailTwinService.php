<?php

namespace App\Services;

use App\Exceptions\TrailTwinDomainException;
use App\Jobs\RenderRecapShareCardJob;
use App\Models\LeaderboardPeriod;
use App\Models\QuarterlyRecap;
use App\Models\TrailTwinMatch;
use App\Models\TrailTwinMatchMember;
use App\Models\TrailTwinProfileSnapshot;
use App\Models\User;
use App\Models\Profile;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class TrailTwinService
{
    public const ALGORITHM_VERSION = 'v1';

    public const PAYLOAD_VERSION = 'v1';

    public const MIN_VERIFIED_VISITS = 1;

    public const SHARE_TTL_DAYS = 7;

    /**
     * @return array{year: int, quarter: int, label: string, starts_at: CarbonImmutable, ends_at: CarbonImmutable}
     */
    public function parsePeriod(string $label, ?CarbonImmutable $now = null): array
    {
        $now = ($now ?? CarbonImmutable::now('UTC'))->setTimezone('UTC');

        if ($label === 'latest') {
            $currentQuarter = (int) ceil($now->month / 3);
            $year = $now->year;
            $quarter = $currentQuarter - 1;
            if ($quarter < 1) {
                $quarter = 4;
                $year--;
            }
        } elseif (preg_match('/^(\d{4})-Q([1-4])$/', $label, $m) === 1) {
            $year = (int) $m[1];
            $quarter = (int) $m[2];
        } else {
            $this->fail('invalid_period', 'Period must be YYYY-Q1..Q4 or latest.', 422);
        }

        $startMonth = (($quarter - 1) * 3) + 1;
        $startsAt = CarbonImmutable::create($year, $startMonth, 1, 0, 0, 0, 'UTC');
        $endsAt = $startsAt->addMonths(3);

        return [
            'year' => $year,
            'quarter' => $quarter,
            'label' => sprintf('%04d-Q%d', $year, $quarter),
            'starts_at' => $startsAt,
            'ends_at' => $endsAt,
        ];
    }

    public function generateQuarter(string $periodLabel, ?CarbonImmutable $now = null): LeaderboardPeriod
    {
        $now = ($now ?? CarbonImmutable::now('UTC'))->setTimezone('UTC');
        $parsed = $this->parsePeriod($periodLabel, $now);

        if ($parsed['ends_at']->gt($now)) {
            $this->fail('period_not_closed', 'Quarterly recaps can only be generated after the quarter closes.', 422);
        }

        return DB::transaction(function () use ($parsed) {
            $period = LeaderboardPeriod::firstOrCreate(
                ['kind' => 'quarter', 'starts_at' => $parsed['starts_at']],
                ['ends_at' => $parsed['ends_at']],
            );

            $this->freezeSnapshots($period, $parsed['starts_at'], $parsed['ends_at']);
            $this->runDeterministicMatching($period);
            $this->buildRecaps($period, $parsed['label']);

            return $period;
        });
    }

    /** @return array<string, mixed> */
    public function getTwin(User $user, string $periodLabel, ?CarbonImmutable $now = null): array
    {
        $parsed = $this->parsePeriod($periodLabel, $now);
        $profile = Profile::where('user_id', $user->id)->first();
        $optedIn = $profile === null ? true : (bool) $profile->trail_twin_opt_in;

        if (! $optedIn) {
            return [
                'period' => $parsed['label'],
                'status' => 'opted_out',
                'match' => null,
            ];
        }

        $period = LeaderboardPeriod::where('kind', 'quarter')
            ->where('starts_at', $parsed['starts_at'])
            ->first();

        if ($period === null) {
            return [
                'period' => $parsed['label'],
                'status' => 'not_ready',
                'match' => null,
            ];
        }

        $snapshot = TrailTwinProfileSnapshot::where('period_id', $period->id)
            ->where('user_id', $user->id)
            ->where('algorithm_version', self::ALGORITHM_VERSION)
            ->first();

        if ($snapshot === null || $snapshot->verified_count < self::MIN_VERIFIED_VISITS) {
            return [
                'period' => $parsed['label'],
                'status' => 'insufficient_activity',
                'match' => null,
            ];
        }

        $membership = TrailTwinMatchMember::where('period_id', $period->id)
            ->where('user_id', $user->id)
            ->first();

        if ($membership === null) {
            return [
                'period' => $parsed['label'],
                'status' => 'unmatched',
                'match' => null,
            ];
        }

        $match = TrailTwinMatch::findOrFail($membership->match_id);
        $partnerMember = TrailTwinMatchMember::where('match_id', $match->id)
            ->where('user_id', '<>', $user->id)
            ->first();
        $partnerProfile = $partnerMember === null
            ? null
            : Profile::where('user_id', $partnerMember->user_id)->first();

        return [
            'period' => $parsed['label'],
            'status' => 'matched',
            'match' => [
                'id' => $match->id,
                'algorithm_version' => $match->algorithm_version,
                'match_score' => round((float) $match->match_score, 4),
                'explanation' => $match->explanation,
                'twin' => $partnerProfile === null ? null : [
                    'display_name' => $partnerProfile->display_name,
                    'avatar_url' => $partnerProfile->avatar_url,
                ],
            ],
        ];
    }

    /** @return array<string, mixed> */
    public function getRecap(User $user, string $periodLabel, ?CarbonImmutable $now = null): array
    {
        $parsed = $this->parsePeriod($periodLabel, $now);
        $profile = Profile::where('user_id', $user->id)->first();
        $privacy = [
            'trail_twin_opt_in' => $profile === null ? true : (bool) $profile->trail_twin_opt_in,
            'public_recaps' => $profile !== null && (bool) $profile->public_recaps,
        ];

        $period = LeaderboardPeriod::where('kind', 'quarter')
            ->where('starts_at', $parsed['starts_at'])
            ->first();

        $recap = $period === null ? null : QuarterlyRecap::where('period_id', $period->id)
            ->where('user_id', $user->id)
            ->where('payload_version', self::PAYLOAD_VERSION)
            ->first();

        return [
            'period' => $parsed['label'],
            'status' => $recap === null ? 'not_ready' : 'ready',
            'recap' => $recap === null ? null : [
                'id' => $recap->id,
                'payload_version' => $recap->payload_version,
                'payload' => $recap->payload,
                'share_card_status' => $recap->share_card_status,
                'share_expires_at' => $recap->share_expires_at?->toIso8601String(),
            ],
            'privacy' => $privacy,
        ];
    }

    /** @return array<string, mixed> */
    public function createShare(User $user, string $periodLabel, ?CarbonImmutable $now = null): array
    {
        $now = ($now ?? CarbonImmutable::now('UTC'))->setTimezone('UTC');
        $parsed = $this->parsePeriod($periodLabel, $now);
        $profile = Profile::where('user_id', $user->id)->first();

        if ($profile === null || ! $profile->public_recaps) {
            $this->fail('recap_private', 'Enable public recaps in privacy settings before sharing.', 403);
        }

        $period = LeaderboardPeriod::where('kind', 'quarter')
            ->where('starts_at', $parsed['starts_at'])
            ->first();

        $recap = $period === null ? null : QuarterlyRecap::where('period_id', $period->id)
            ->where('user_id', $user->id)
            ->where('payload_version', self::PAYLOAD_VERSION)
            ->first();

        if ($recap === null) {
            $this->fail('not_found', 'No recap is available for this quarter.', 404);
        }

        $token = bin2hex(random_bytes(24));
        $digestHex = hash('sha256', $token);
        $expiresAt = $now->addDays(self::SHARE_TTL_DAYS);

        DB::update(
            'UPDATE quarterly_recaps
             SET share_token_digest = decode(?, \'hex\'),
                 share_expires_at = ?,
                 share_card_status = \'pending\'
             WHERE id = ?',
            [$digestHex, $expiresAt->toIso8601String(), $recap->id],
        );

        RenderRecapShareCardJob::dispatch($recap->id);

        return [
            'token' => $token,
            'share_url' => url("/api/v1/recaps/share/{$token}"),
            'expires_at' => $expiresAt->toIso8601String(),
            'share_card_status' => 'pending',
        ];
    }

    /** @return array<string, mixed> */
    public function resolveShare(string $token, ?CarbonImmutable $now = null): array
    {
        $now = ($now ?? CarbonImmutable::now('UTC'))->setTimezone('UTC');
        $digestHex = hash('sha256', $token);

        $row = DB::selectOne(
            'SELECT qr.id, qr.payload_version, qr.payload, qr.share_expires_at,
                    qr.share_card_path, qr.share_card_status, up.public_recaps
             FROM quarterly_recaps qr
             JOIN user_profiles up ON up.user_id = qr.user_id
             WHERE qr.share_token_digest = decode(?, \'hex\')
             LIMIT 1',
            [$digestHex],
        );

        if ($row === null || ! $row->public_recaps) {
            $this->fail('not_found', 'This shared recap is not available.', 404);
        }

        if ($row->share_expires_at !== null && CarbonImmutable::parse($row->share_expires_at)->lte($now)) {
            $this->fail('share_expired', 'This shared recap link has expired.', 410);
        }

        $cardSvg = null;
        if ($row->share_card_status === 'ready' && is_string($row->share_card_path) && Storage::disk('local')->exists($row->share_card_path)) {
            $cardSvg = Storage::disk('local')->get($row->share_card_path);
        }

        return [
            'payload_version' => $row->payload_version,
            'payload' => is_string($row->payload) ? json_decode($row->payload, true) : $row->payload,
            'share_card_status' => $row->share_card_status,
            'share_card_svg' => $cardSvg,
            'expires_at' => $row->share_expires_at !== null
                ? CarbonImmutable::parse($row->share_expires_at)->setTimezone('UTC')->toIso8601String()
                : null,
        ];
    }

    /**
     * @param  array{trail_twin_opt_in?: bool, public_recaps?: bool}  $data
     * @return array{trail_twin_opt_in: bool, public_recaps: bool}
     */
    public function updatePrivacy(User $user, array $data): array
    {
        $profile = Profile::where('user_id', $user->id)->first();
        if ($profile === null) {
            $profile = Profile::create([
                'user_id' => $user->id,
                'display_name' => 'Hiker',
                'trail_twin_opt_in' => $data['trail_twin_opt_in'] ?? true,
                'public_recaps' => $data['public_recaps'] ?? false,
            ]);
        } else {
            if (array_key_exists('trail_twin_opt_in', $data)) {
                $profile->trail_twin_opt_in = (bool) $data['trail_twin_opt_in'];
            }
            if (array_key_exists('public_recaps', $data)) {
                $profile->public_recaps = (bool) $data['public_recaps'];
            }
            $profile->save();
        }

        return [
            'trail_twin_opt_in' => (bool) $profile->trail_twin_opt_in,
            'public_recaps' => (bool) $profile->public_recaps,
        ];
    }

    private function freezeSnapshots(LeaderboardPeriod $period, CarbonImmutable $startsAt, CarbonImmutable $endsAt): void
    {
        $rows = DB::select(
            "SELECT uc.user_id,
                    COUNT(*)::int AS visit_count,
                    COUNT(*) FILTER (WHERE uc.verification_status = 'verified')::int AS verified_count,
                    COALESCE(SUM(COALESCE(d.elevation_m, 0)) FILTER (WHERE uc.verification_status = 'verified'), 0)::bigint AS total_elevation_m,
                    COUNT(*) FILTER (WHERE uc.verification_status = 'verified' AND d.difficulty = 'minor')::int AS minor_count,
                    COUNT(*) FILTER (WHERE uc.verification_status = 'verified' AND d.difficulty = 'major')::int AS major_count,
                    COUNT(*) FILTER (WHERE uc.verification_status = 'verified' AND d.difficulty = 'technical')::int AS technical_count,
                    COUNT(DISTINCT DATE(uc.logged_at AT TIME ZONE 'UTC'))::int AS activity_days
             FROM user_checkins uc
             JOIN destinations d ON d.id = uc.destination_id AND d.deleted_at IS NULL
             JOIN users u ON u.id = uc.user_id AND u.status = 'active' AND u.deleted_at IS NULL
             WHERE uc.deleted_at IS NULL
               AND uc.logged_at >= ?
               AND uc.logged_at < ?
             GROUP BY uc.user_id",
            [$startsAt->toIso8601String(), $endsAt->toIso8601String()],
        );

        foreach ($rows as $row) {
            $exists = TrailTwinProfileSnapshot::where('period_id', $period->id)
                ->where('user_id', $row->user_id)
                ->where('algorithm_version', self::ALGORITHM_VERSION)
                ->exists();
            if ($exists) {
                continue;
            }

            $regionRows = DB::select(
                'SELECT d.region, COUNT(*)::int AS c
                 FROM user_checkins uc
                 JOIN destinations d ON d.id = uc.destination_id AND d.deleted_at IS NULL
                 WHERE uc.user_id = ?
                   AND uc.deleted_at IS NULL
                   AND uc.logged_at >= ?
                   AND uc.logged_at < ?
                 GROUP BY d.region
                 ORDER BY c DESC, d.region ASC
                 LIMIT 3',
                [$row->user_id, $startsAt->toIso8601String(), $endsAt->toIso8601String()],
            );
            $regions = array_map(fn ($r) => (string) $r->region, $regionRows);

            TrailTwinProfileSnapshot::create([
                'id' => Str::uuid()->toString(),
                'period_id' => $period->id,
                'user_id' => $row->user_id,
                'algorithm_version' => self::ALGORITHM_VERSION,
                'visit_count' => (int) $row->visit_count,
                'verified_count' => (int) $row->verified_count,
                'total_elevation_m' => (int) $row->total_elevation_m,
                'minor_count' => (int) $row->minor_count,
                'major_count' => (int) $row->major_count,
                'technical_count' => (int) $row->technical_count,
                'activity_days' => (int) $row->activity_days,
                'preferred_regions' => $regions,
            ]);
        }
    }

    private function runDeterministicMatching(LeaderboardPeriod $period): void
    {
        if (TrailTwinMatch::where('period_id', $period->id)->where('algorithm_version', self::ALGORITHM_VERSION)->exists()) {
            return;
        }

        // Exclude opted-out and insufficient-activity users before candidate scoring.
        $eligible = TrailTwinProfileSnapshot::query()
            ->select('trail_twin_profile_snapshots.*')
            ->join('user_profiles', 'user_profiles.user_id', '=', 'trail_twin_profile_snapshots.user_id')
            ->where('trail_twin_profile_snapshots.period_id', $period->id)
            ->where('trail_twin_profile_snapshots.algorithm_version', self::ALGORITHM_VERSION)
            ->where('trail_twin_profile_snapshots.verified_count', '>=', self::MIN_VERIFIED_VISITS)
            ->where('user_profiles.trail_twin_opt_in', true)
            ->orderBy('trail_twin_profile_snapshots.user_id')
            ->get()
            ->values();

        if ($eligible->count() < 2) {
            return;
        }

        $blockedPairs = [];
        foreach (DB::table('user_blocks')->select('blocker_user_id', 'blocked_user_id')->get() as $block) {
            $a = (string) $block->blocker_user_id;
            $b = (string) $block->blocked_user_id;
            $key = $a < $b ? "{$a}:{$b}" : "{$b}:{$a}";
            $blockedPairs[$key] = true;
        }

        $candidates = [];
        $count = $eligible->count();
        for ($i = 0; $i < $count; $i++) {
            for ($j = $i + 1; $j < $count; $j++) {
                $a = $eligible[$i];
                $b = $eligible[$j];
                $u1 = (string) $a->user_id;
                $u2 = (string) $b->user_id;
                $pairKey = $u1 < $u2 ? "{$u1}:{$u2}" : "{$u2}:{$u1}";
                if (isset($blockedPairs[$pairKey])) {
                    continue;
                }
                [$score, $explanation] = $this->scorePair($a, $b);
                $candidates[] = [
                    'u1' => $u1 < $u2 ? $u1 : $u2,
                    'u2' => $u1 < $u2 ? $u2 : $u1,
                    'score' => $score,
                    'explanation' => $explanation,
                ];
            }
        }

        usort($candidates, function (array $x, array $y): int {
            if ($x['score'] !== $y['score']) {
                return $y['score'] <=> $x['score'];
            }
            if ($x['u1'] !== $y['u1']) {
                return strcmp($x['u1'], $y['u1']);
            }

            return strcmp($x['u2'], $y['u2']);
        });

        $matched = [];
        foreach ($candidates as $pair) {
            if (isset($matched[$pair['u1']]) || isset($matched[$pair['u2']])) {
                continue;
            }
            $matched[$pair['u1']] = true;
            $matched[$pair['u2']] = true;

            $match = TrailTwinMatch::create([
                'id' => Str::uuid()->toString(),
                'period_id' => $period->id,
                'algorithm_version' => self::ALGORITHM_VERSION,
                'match_score' => $pair['score'],
                'explanation' => $pair['explanation'],
            ]);

            TrailTwinMatchMember::create([
                'match_id' => $match->id,
                'period_id' => $period->id,
                'user_id' => $pair['u1'],
            ]);
            TrailTwinMatchMember::create([
                'match_id' => $match->id,
                'period_id' => $period->id,
                'user_id' => $pair['u2'],
            ]);
        }
    }

    /**
     * Symmetric score in [0, 1] with human-readable explanation factors.
     *
     * @return array{0: float, 1: array<string, mixed>}
     */
    private function scorePair(TrailTwinProfileSnapshot $a, TrailTwinProfileSnapshot $b): array
    {
        $dot = ($a->minor_count * $b->minor_count)
            + ($a->major_count * $b->major_count)
            + ($a->technical_count * $b->technical_count);
        $magA = sqrt(($a->minor_count ** 2) + ($a->major_count ** 2) + ($a->technical_count ** 2));
        $magB = sqrt(($b->minor_count ** 2) + ($b->major_count ** 2) + ($b->technical_count ** 2));
        $difficultySim = ($magA > 0 && $magB > 0) ? $dot / ($magA * $magB) : 0.0;

        $regA = array_values(array_unique($a->preferred_regions ?? []));
        $regB = array_values(array_unique($b->preferred_regions ?? []));
        $sharedRegions = array_values(array_intersect($regA, $regB));
        sort($sharedRegions);
        $unionCount = count(array_unique(array_merge($regA, $regB)));
        $regionSim = $unionCount > 0 ? count($sharedRegions) / $unionCount : 0.0;

        $maxElev = max($a->total_elevation_m, $b->total_elevation_m, 1);
        $elevSim = 1.0 - (abs($a->total_elevation_m - $b->total_elevation_m) / $maxElev);

        $maxVerified = max($a->verified_count, $b->verified_count, 1);
        $activitySim = 1.0 - (abs($a->verified_count - $b->verified_count) / $maxVerified);

        $score = round(
            (0.40 * $difficultySim) + (0.30 * $regionSim) + (0.15 * $elevSim) + (0.15 * $activitySim),
            5,
        );

        return [$score, [
            'shared_regions' => $sharedRegions,
            'difficulty_similarity' => round($difficultySim, 3),
            'elevation_similarity' => round($elevSim, 3),
            'activity_similarity' => round($activitySim, 3),
        ]];
    }

    private function buildRecaps(LeaderboardPeriod $period, string $periodLabel): void
    {
        $snapshots = TrailTwinProfileSnapshot::where('period_id', $period->id)
            ->where('algorithm_version', self::ALGORITHM_VERSION)
            ->get();

        foreach ($snapshots as $snapshot) {
            $exists = QuarterlyRecap::where('period_id', $period->id)
                ->where('user_id', $snapshot->user_id)
                ->where('payload_version', self::PAYLOAD_VERSION)
                ->exists();
            if ($exists) {
                continue;
            }

            $membership = TrailTwinMatchMember::where('period_id', $period->id)
                ->where('user_id', $snapshot->user_id)
                ->first();

            $twinSummary = null;
            if ($membership !== null) {
                $match = TrailTwinMatch::find($membership->match_id);
                $partner = TrailTwinMatchMember::where('match_id', $membership->match_id)
                    ->where('user_id', '<>', $snapshot->user_id)
                    ->first();
                $partnerProfile = $partner === null
                    ? null
                    : Profile::where('user_id', $partner->user_id)->first();
                if ($match !== null && $partnerProfile !== null) {
                    $twinSummary = [
                        'display_name' => $partnerProfile->display_name,
                        'avatar_url' => $partnerProfile->avatar_url,
                        'match_score' => round((float) $match->match_score, 4),
                        'shared_regions' => $match->explanation['shared_regions'] ?? [],
                    ];
                }
            }

            QuarterlyRecap::create([
                'id' => Str::uuid()->toString(),
                'period_id' => $period->id,
                'user_id' => $snapshot->user_id,
                'payload_version' => self::PAYLOAD_VERSION,
                'payload' => [
                    'period' => $periodLabel,
                    'visit_count' => $snapshot->visit_count,
                    'verified_count' => $snapshot->verified_count,
                    'total_elevation_m' => $snapshot->total_elevation_m,
                    'activity_days' => $snapshot->activity_days,
                    'difficulty_mix' => [
                        'minor' => $snapshot->minor_count,
                        'major' => $snapshot->major_count,
                        'technical' => $snapshot->technical_count,
                    ],
                    'preferred_regions' => $snapshot->preferred_regions ?? [],
                    'twin' => $twinSummary,
                ],
            ]);
        }
    }

    private function fail(string $code, string $message, int $status = 409): never
    {
        throw new TrailTwinDomainException($code, $message, $status);
    }
}
