<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\LeaderboardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LeaderboardController extends Controller
{
    public function __construct(private readonly LeaderboardService $service) {}

    public function index(Request $request, string $period): JsonResponse
    {
        $scope = (string) $request->query('scope', 'global');
        $region = $request->query('region');
        $cursor = $request->query('cursor');
        $limit = min(50, max(1, (int) $request->query('limit', 20)));

        return response()->json(
            $this->service->list($period, $scope, is_string($region) ? $region : null, is_string($cursor) ? $cursor : null, $limit)
        );
    }

    public function me(Request $request, string $period): JsonResponse
    {
        $scope = (string) $request->query('scope', 'global');
        $region = $request->query('region');

        return response()->json(
            $this->service->me($request->user(), $period, $scope, is_string($region) ? $region : null)
        );
    }

    public function adjust(Request $request): JsonResponse
    {
        if (! $request->user()?->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Admin access required.'], 403);
        }

        $validated = $request->validate([
            'user_id' => ['required', 'uuid', 'exists:users,id'],
            'period' => ['required', 'string'],
            'points' => ['required', 'integer', 'not_in:0'],
            'reason' => ['required', 'string', 'min:3', 'max:500'],
            'destination_id' => ['nullable', 'uuid', 'exists:destinations,id'],
        ]);

        $event = $this->service->adjust(
            admin: $request->user(),
            userId: (string) $validated['user_id'],
            periodParam: $validated['period'],
            points: (int) $validated['points'],
            reason: $validated['reason'],
            destinationId: $validated['destination_id'] ?? null,
        );

        return response()->json([
            'data' => [
                'id' => $event->id,
                'user_id' => $event->user_id,
                'points' => $event->points,
                'event_type' => $event->event_type,
                'reason' => $event->reason,
            ],
        ], 201);
    }
}
