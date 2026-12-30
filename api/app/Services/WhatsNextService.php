<?php

namespace App\Services;

use App\Http\Resources\DestinationDetailResource;
use App\Models\Destination;
use App\Models\DestinationRecommendation;
use App\Models\SavedDestination;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

class WhatsNextService
{
    private const RECENT_EXCLUSION = 20;

    private const CATEGORIES = ['peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark'];

    private const DIFFICULTIES = ['minor', 'major', 'technical'];

    private const REGIONS = [
        'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
        'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
        'Region VII', 'Region VIII', 'Region IX', 'Region X',
        'Region XI', 'Region XII', 'Region XIII', 'BARMM',
    ];

    /**
     * @param  array{categories?: array, difficulties?: array, regions?: array, max_elevation_m?: int, exclude_ids?: array}  $filters
     */
    public function pick(User $user, array $filters): array
    {
        $applied = $this->sanitize($filters);
        $eligible = $this->eligibleQuery($applied);
        $total = (clone $eligible)->count();

        if ($total === 0) {
            return [
                'data' => null,
                'meta' => [
                    'relax' => $this->relaxSuggestions($applied),
                    'applied_filters' => $this->publicFilters($applied),
                ],
            ];
        }

        $recentIds = DestinationRecommendation::query()
            ->where('user_id', $user->id)
            ->orderByDesc('recommended_at')
            ->orderByDesc('id')
            ->limit(self::RECENT_EXCLUSION)
            ->pluck('destination_id')
            ->all();

        $pool = $eligible;
        $excludedCount = 0;
        if ($recentIds !== []) {
            $candidate = clone $eligible;
            $candidate->whereNotIn('destinations.id', $recentIds);
            $candidateCount = $candidate->count();
            if ($candidateCount > 0) {
                $pool = $candidate;
                $excludedCount = $total - $candidateCount;
            }
        }

        $picked = $pool->inRandomOrder()->first();
        if ($picked === null) {
            return [
                'data' => null,
                'meta' => [
                    'relax' => $this->relaxSuggestions($applied),
                    'applied_filters' => $this->publicFilters($applied),
                ],
            ];
        }

        DestinationRecommendation::create([
            'user_id' => $user->id,
            'destination_id' => $picked->id,
            'filter_fingerprint' => $this->fingerprint($applied),
            'recommended_at' => CarbonImmutable::now('UTC'),
        ]);

        $picked->load('mainTrail');

        return [
            'data' => (new DestinationDetailResource($picked))->resolve(),
            'meta' => [
                'eligible_count' => $total,
                'excluded_recent_count' => $excludedCount,
                'applied_filters' => $this->publicFilters($applied),
                'access_status' => $this->effectiveStatus($picked),
            ],
        ];
    }

    public function save(User $user, string $destinationId): SavedDestination
    {
        return SavedDestination::firstOrCreate([
            'user_id' => $user->id,
            'destination_id' => $destinationId,
        ], [
            'saved_at' => CarbonImmutable::now('UTC'),
        ]);
    }

    /**
     * @return int deleted row count (0 when not saved)
     */
    public function unsave(User $user, string $destinationId): int
    {
        return SavedDestination::query()
            ->where('user_id', $user->id)
            ->where('destination_id', $destinationId)
            ->delete();
    }

    public function savedFor(User $user)
    {
        return SavedDestination::query()
            ->with(['destination.mainTrail'])
            ->where('user_id', $user->id)
            ->orderByDesc('saved_at')
            ->get();
    }

    public function isSaved(User $user, string $destinationId): bool
    {
        return SavedDestination::query()
            ->where('user_id', $user->id)
            ->where('destination_id', $destinationId)
            ->exists();
    }

    /**
     * @param  array{categories?: array, difficulties?: array, regions?: array, max_elevation_m?: int, exclude_ids?: array}  $filters
     */
    private function eligibleQuery(array $filters): Builder
    {
        $query = Destination::query()
            ->with('mainTrail')
            ->where('destinations.status', 'verified')
            ->whereDoesntHave('mainTrail', fn (Builder $q) => $q->where('access_status', 'closed'))
            ->whereHas('mainTrail')
            ->select(['destinations.*'])
            ->selectRaw('ST_Y(destinations.location::geometry) AS latitude')
            ->selectRaw('ST_X(destinations.location::geometry) AS longitude');

        if (! empty($filters['categories'])) {
            $query->whereIn('destinations.category', $filters['categories']);
        }
        if (! empty($filters['difficulties'])) {
            $query->whereIn('destinations.difficulty', $filters['difficulties']);
        }
        if (! empty($filters['regions'])) {
            $query->whereIn('destinations.region', $filters['regions']);
        }
        if (isset($filters['max_elevation_m'])) {
            $query->where('destinations.elevation_m', '<=', $filters['max_elevation_m']);
        }
        if (! empty($filters['exclude_ids'])) {
            $query->whereNotIn('destinations.id', $filters['exclude_ids']);
        }

        return $query;
    }

    private function effectiveStatus(Destination $destination): string
    {
        $trail = $destination->mainTrail;
        if ($trail === null) {
            return 'unknown';
        }
        if ($trail->access_status === 'closed') {
            return 'closed';
        }
        $checkedAt = $trail->access_status_checked_at;
        if ($checkedAt === null) {
            return 'unknown';
        }
        if (CarbonImmutable::parse($checkedAt)->lt(CarbonImmutable::now('UTC')->subDays(90))) {
            return 'unknown';
        }

        return $trail->access_status;
    }

    private function relaxSuggestions(array $applied): array
    {
        $suggestions = [];
        if (! empty($applied['difficulties'])) {
            $suggestions[] = 'difficulties';
        }
        if (! empty($applied['regions'])) {
            $suggestions[] = 'regions';
        }
        if (! empty($applied['categories'])) {
            $suggestions[] = 'categories';
        }
        if (isset($applied['max_elevation_m'])) {
            $suggestions[] = 'max_elevation_m';
        }

        return $suggestions;
    }

    private function sanitize(array $filters): array
    {
        $sanitized = [];

        $categories = array_values(array_intersect((array) ($filters['categories'] ?? []), self::CATEGORIES));
        if ($categories !== []) {
            $sanitized['categories'] = $categories;
        }

        $difficulties = array_values(array_intersect((array) ($filters['difficulties'] ?? []), self::DIFFICULTIES));
        if ($difficulties !== []) {
            $sanitized['difficulties'] = $difficulties;
        }

        $regions = array_values(array_intersect((array) ($filters['regions'] ?? []), self::REGIONS));
        if ($regions !== []) {
            $sanitized['regions'] = $regions;
        }

        if (isset($filters['max_elevation_m']) && is_numeric($filters['max_elevation_m'])) {
            $sanitized['max_elevation_m'] = (int) $filters['max_elevation_m'];
        }

        $excludeIds = array_values(array_filter((array) ($filters['exclude_ids'] ?? []), fn ($id) => is_string($id) && $id !== ''));
        if ($excludeIds !== []) {
            $sanitized['exclude_ids'] = $excludeIds;
        }

        return $sanitized;
    }

    private function publicFilters(array $applied): array
    {
        unset($applied['exclude_ids']);

        return $applied;
    }

    private function fingerprint(array $applied): string
    {
        $normalized = $applied;
        unset($normalized['exclude_ids']);
        ksort($normalized);

        return hash('sha256', json_encode($normalized, JSON_THROW_ON_ERROR));
    }
}
