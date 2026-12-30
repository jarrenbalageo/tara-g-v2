<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\DestinationDetailResource;
use App\Services\WhatsNextService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class DiscoveryController extends Controller
{
    public function __construct(private readonly WhatsNextService $service) {}

    public function pick(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'categories' => ['sometimes', 'array'],
            'categories.*' => ['string'],
            'difficulties' => ['sometimes', 'array'],
            'difficulties.*' => ['string'],
            'regions' => ['sometimes', 'array'],
            'regions.*' => ['string'],
            'max_elevation_m' => ['sometimes', 'nullable', 'integer', 'min:0'],
            'exclude_ids' => ['sometimes', 'array'],
            'exclude_ids.*' => ['string'],
        ]);

        try {
            return response()->json($this->service->pick($request->user(), $validated));
        } catch (\Throwable $error) {
            report($error);

            return response()->json(['code' => 'server_error', 'message' => 'Could not pick a destination.'], 500);
        }
    }

    public function save(Request $request, string $destination): JsonResponse
    {
        if (! Str::isUuid($destination)) {
            abort(404);
        }
        $dest = \App\Models\Destination::whereKey($destination)->first();
        if ($dest === null) {
            abort(404);
        }

        $saved = $this->service->save($request->user(), $destination);
        $dest->load('mainTrail');

        return response()->json([
            'data' => [
                'destination_id' => $saved->destination_id,
                'saved_at' => $saved->saved_at?->toIso8601String(),
                'destination' => (new DestinationDetailResource($dest))->resolve(),
            ],
        ], 201);
    }

    public function unsave(Request $request, string $destination): JsonResponse
    {
        if (! Str::isUuid($destination)) {
            abort(404);
        }

        $this->service->unsave($request->user(), $destination);

        return response()->json(['data' => ['destination_id' => $destination, 'saved' => false]]);
    }

    public function saved(Request $request): JsonResponse
    {
        $rows = $this->service->savedFor($request->user());

        return response()->json([
            'data' => $rows->map(fn ($saved) => $saved->destination !== null
                ? (new DestinationDetailResource($saved->destination))->resolve()
                : null)->filter()->values()->all(),
        ]);
    }
}
