<?php

namespace App\Services;

use App\Models\LeaderboardEntry;
use App\Models\LeaderboardPeriod;
use App\Models\LeaderboardSnapshot;
use App\Models\PointEvent;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class LeaderboardService
{
    public function resolvePeriod(string $periodParam): LeaderboardPeriod
    {
        if ($periodParam === 'current') {
            return LeaderboardPeriod::monthFor(CarbonImmutable::now('UTC'));
        }
        if (! preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $periodParam)) {
            throw ValidationException::withMessages([
                'period' => ['Period must be "current" or YYYY-MM.'],
            ]);
        }

        return LeaderboardPeriod::monthFor(
            CarbonImmutable::createFromFormat('Y-m', $periodParam, 'UTC')->startOfMonth()
        );
    }

    public function normalizeScope(string $scope, ?string $region): array
    {
        if ($scope === 'global') {
            return ['global', '*'];
        }
        if ($scope === 'region') {
            $trimmed = trim((string) $region);
            if ($trimmed === '') {
                throw ValidationException::withMessages([
                    'region' => ['Region is required when scope is region.'],
                ]);
            }

            return ['region', $trimmed];
        }

        throw ValidationException::withMessages([
            'scope' => ['Scope must be global or region.'],
        ]);
    }

    public function rebuildSnapshot(
        LeaderboardPeriod $period,
        string $scope,
        string $scopeKey,
    ): LeaderboardSnapshot {
        return DB::transaction(function () use ($period, $scope, $scopeKey) {
            $snapshot = LeaderboardSnapshot::firstOrCreate(
                [
                    'period_id' => $period->id,
                    'scope' => $scope,
                    'scope_key' => $scopeKey,
                ],
                ['status' => 'building'],
            );

            $query = DB::table('point_events')
                ->where('point_events.period_id', $period->id)
                ->selectRaw('point_events.user_id')
                ->selectRaw('SUM(point_events.points) AS points')
                ->selectRaw("SUM(CASE WHEN point_events.event_type = 'award' THEN 1 ELSE 0 END) AS verified_count")
                ->selectRaw('MAX(point_events.created_at) AS last_point_at')
                ->groupBy('point_events.user_id')
                ->havingRaw('SUM(point_events.points) > 0')
                ->orderByDesc('points')
                ->orderByDesc('verified_count')
                ->orderBy('last_point_at')
                ->orderBy('point_events.user_id');

            if ($scope === 'region') {
                $query->join('destinations', 'destinations.id', '=', 'point_events.destination_id')
                    ->where('destinations.region', $scopeKey);
            }

            $rows = $query->get();

            LeaderboardEntry::where('snapshot_id', $snapshot->id)->delete();

            $insert = [];
            $rank = 1;
            foreach ($rows as $row) {
                $insert[] = [
                    'snapshot_id' => $snapshot->id,
                    'user_id' => (string) $row->user_id,
                    'rank' => $rank++,
                    'points' => (int) $row->points,
                    'verified_count' => (int) $row->verified_count,
                    'last_point_at' => $row->last_point_at,
                ];
            }

            if ($insert !== []) {
                LeaderboardEntry::insert($insert);
            }

            $snapshot->forceFill([
                'status' => 'completed',
                'generated_at' => CarbonImmutable::now('UTC'),
            ])->save();

            return $snapshot->fresh();
        });
    }

    public function getOrBuildSnapshot(
        LeaderboardPeriod $period,
        string $scope,
        string $scopeKey,
    ): LeaderboardSnapshot {
        $existing = LeaderboardSnapshot::where('period_id', $period->id)
            ->where('scope', $scope)
            ->where('scope_key', $scopeKey)
            ->where('status', 'completed')
            ->first();

        if ($existing !== null) {
            return $existing;
        }

        return $this->rebuildSnapshot($period, $scope, $scopeKey);
    }

    public function list(
        string $periodParam,
        string $scope,
        ?string $region,
        ?string $cursor,
        int $limit = 20,
    ): array {
        $period = $this->resolvePeriod($periodParam);
        [$normScope, $scopeKey] = $this->normalizeScope($scope, $region);
        $snapshot = $this->rebuildSnapshot($period, $normScope, $scopeKey);

        $afterRank = is_numeric($cursor) ? max(0, (int) $cursor) : 0;
        $entries = LeaderboardEntry::query()
            ->with(['user.profile'])
            ->where('snapshot_id', $snapshot->id)
            ->where('rank', '>', $afterRank)
            ->orderBy('rank')
            ->limit($limit + 1)
            ->get();

        $hasMore = $entries->count() > $limit;
        if ($hasMore) {
            $entries = $entries->slice(0, $limit)->values();
        }
        $nextCursor = $hasMore ? (string) $entries->last()->rank : null;

        return [
            'data' => $entries->map(fn (LeaderboardEntry $entry) => [
                'rank' => $entry->rank,
                'user_id' => $entry->user_id,
                'display_name' => $entry->user?->profile?->display_name ?? 'Hiker',
                'avatar_url' => $entry->user?->profile?->avatar_url,
                'points' => $entry->points,
                'verified_count' => $entry->verified_count,
            ])->all(),
            'meta' => [
                'period' => $period->starts_at->format('Y-m'),
                'scope' => $normScope,
                'region' => $normScope === 'region' ? $scopeKey : null,
                'generated_at' => $snapshot->generated_at?->toIso8601String(),
                'next_cursor' => $nextCursor,
            ],
        ];
    }

    public function me(
        User $user,
        string $periodParam,
        string $scope,
        ?string $region,
    ): array {
        $period = $this->resolvePeriod($periodParam);
        [$normScope, $scopeKey] = $this->normalizeScope($scope, $region);
        $snapshot = $this->rebuildSnapshot($period, $normScope, $scopeKey);

        $entry = LeaderboardEntry::where('snapshot_id', $snapshot->id)
            ->where('user_id', $user->id)
            ->first();

        $bestPrevious = (int) (DB::table('point_events')
            ->join('leaderboard_periods', 'leaderboard_periods.id', '=', 'point_events.period_id')
            ->where('point_events.user_id', $user->id)
            ->where('leaderboard_periods.kind', 'month')
            ->where('leaderboard_periods.starts_at', '<', $period->starts_at)
            ->selectRaw('SUM(point_events.points) AS total')
            ->groupBy('point_events.period_id')
            ->orderByDesc('total')
            ->value('total') ?? 0);

        return [
            'data' => [
                'period' => $period->starts_at->format('Y-m'),
                'scope' => $normScope,
                'region' => $normScope === 'region' ? $scopeKey : null,
                'rank' => $entry?->rank,
                'points' => $entry?->points ?? 0,
                'verified_count' => $entry?->verified_count ?? 0,
                'best_previous_month_points' => max(0, $bestPrevious),
                'generated_at' => $snapshot->generated_at?->toIso8601String(),
            ],
        ];
    }

    public function adjust(
        User $admin,
        string $userId,
        string $periodParam,
        int $points,
        string $reason,
        ?string $destinationId = null,
    ): PointEvent {
        $period = $this->resolvePeriod($periodParam);

        $event = PointEvent::create([
            'user_id' => $userId,
            'destination_id' => $destinationId,
            'period_id' => $period->id,
            'award_month' => $period->starts_at->toDateString(),
            'event_type' => 'adjustment',
            'points' => $points,
            'reason' => $reason,
            'created_by_user_id' => $admin->id,
        ]);

        $this->rebuildSnapshot($period, 'global', '*');

        return $event;
    }
}
