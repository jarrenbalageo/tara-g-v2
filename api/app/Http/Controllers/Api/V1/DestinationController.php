<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\DestinationIndexRequest;
use App\Http\Resources\DestinationDetailResource;
use App\Http\Resources\DestinationListResource;
use App\Models\Destination;
use App\Support\CursorPage;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class DestinationController extends Controller
{
    public function index(DestinationIndexRequest $request): JsonResponse
    {
        $filters = $request->validated();
        $after = $this->decodeCursor($filters['cursor'] ?? null);

        $query = Destination::query()
            ->with('mainTrail')
            ->where('status', 'verified')
            ->select(['id', 'name', 'slug', 'category', 'difficulty', 'region', 'elevation_m'])
            ->selectRaw('ST_Y(location::geometry) as latitude')
            ->selectRaw('ST_X(location::geometry) as longitude');

        if (isset($filters['category'])) {
            $query->where('category', $filters['category']);
        }
        if (isset($filters['difficulty'])) {
            $query->where('difficulty', $filters['difficulty']);
        }
        if ($after !== null) {
            $query->where(function ($q) use ($after) {
                $q->where('name', '>', $after['name'])
                    ->orWhere(function ($q) use ($after) {
                        $q->where('name', $after['name'])->where('id', '>', $after['id']);
                    });
            });
        }

        $rows = $query->orderBy('name')->orderBy('id')->limit(21)->get();
        $nextCursor = null;
        if ($rows->count() === 21) {
            $last = $rows[19];
            $nextCursor = $this->encodeCursor(['name' => $last->name, 'id' => $last->id]);
            $rows = $rows->take(20);
        }

        $data = $rows->map(fn (Destination $row) => (new DestinationListResource($row))->resolve())->values()->all();

        return response()->json(CursorPage::make($data, $nextCursor));
    }

    public function show(string $destination): JsonResponse
    {
        if (! Str::isUuid($destination)) {
            abort(404);
        }

        $row = Destination::query()
            ->with('mainTrail')
            ->where('status', 'verified')
            ->whereKey($destination)
            ->select([
                'id', 'name', 'slug', 'category', 'difficulty', 'region', 'elevation_m',
                'province', 'municipality', 'estimated_duration_minutes', 'jump_off_name', 'claim_radius_m',
            ])
            ->selectRaw('ST_Y(location::geometry) as latitude')
            ->selectRaw('ST_X(location::geometry) as longitude')
            ->first();

        if ($row === null) {
            abort(404);
        }

        return response()->json([
            'data' => (new DestinationDetailResource($row))->resolve(),
        ]);
    }

    /**
     * @param  array{name: string, id: string}  $payload
     */
    private function encodeCursor(array $payload): string
    {
        return rtrim(strtr(base64_encode(json_encode($payload)), '+/', '-_'), '=');
    }

    /**
     * @return array{name: string, id: string}|null
     */
    private function decodeCursor(?string $cursor): ?array
    {
        if ($cursor === null) {
            return null;
        }

        $padded = strtr($cursor, '-_', '+/');
        $remainder = strlen($padded) % 4;
        if ($remainder > 0) {
            $padded .= str_repeat('=', 4 - $remainder);
        }

        $json = base64_decode($padded, true);
        $payload = is_string($json) ? json_decode($json, true) : null;
        if (! is_array($payload) || ! isset($payload['name'], $payload['id'])
            || ! is_string($payload['name']) || ! is_string($payload['id'])) {
            throw ValidationException::withMessages([
                'cursor' => ['The cursor is invalid.'],
            ]);
        }

        return ['name' => $payload['name'], 'id' => $payload['id']];
    }
}
