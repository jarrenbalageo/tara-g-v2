<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\TripRoomDomainException;
use App\Http\Controllers\Controller;
use App\Models\TripRoom;
use App\Services\TripRoomService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class TripRoomController extends Controller
{
    public function __construct(private readonly TripRoomService $service) {}

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'destination_id' => ['required', 'uuid', 'exists:destinations,id'],
            'title' => ['required', 'string', 'max:120'],
            'target_at' => ['required', 'date', 'after:now'],
            'max_slots' => ['required', 'integer', 'between:2,100'],
            'invite_expires_at' => ['sometimes', 'nullable', 'date', 'after:now'],
        ]);

        return $this->handle(function () use ($request, $validated) {
            $result = $this->service->create($request->user(), $validated);
            $data = $this->service->present($result['room'], $request->user());
            $data['invite_token'] = $result['token'];
            $data['invite_url'] = $this->service->inviteUrl($result['token']);

            return response()->json(['data' => $data], 201);
        });
    }

    public function index(Request $request): JsonResponse
    {
        $status = $request->query('status');
        if ($status !== null && ! in_array($status, ['open', 'locked', 'completed', 'cancelled'], true)) {
            return response()->json(['code' => 'validation', 'message' => 'Invalid status filter.'], 422);
        }

        $rooms = $this->service->myRooms($request->user(), $status);

        return response()->json([
            'data' => $rooms->map(fn (TripRoom $room) => $this->service->present($room, $request->user()))->all(),
        ]);
    }

    public function show(Request $request, string $room): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel) {
            if (! $this->service->isJoinedMember($roomModel, $request->user()->id)) {
                throw new TripRoomDomainException('forbidden', 'Only room members can view this room.', 403);
            }

            return response()->json(['data' => $this->service->present($roomModel, $request->user())]);
        });
    }

    public function update(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'title' => ['sometimes', 'string', 'max:120'],
            'target_at' => ['sometimes', 'date', 'after:now'],
            'max_slots' => ['sometimes', 'integer', 'between:2,100'],
            'invite_expires_at' => ['sometimes', 'nullable', 'date', 'after:now'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($this->service->update($request->user(), $roomModel, $validated), $request->user()),
        ]));
    }

    public function lock(Request $request, string $room): JsonResponse
    {
        return $this->transition($request, $room, fn ($user, $model) => $this->service->lock($user, $model));
    }

    public function complete(Request $request, string $room): JsonResponse
    {
        return $this->transition($request, $room, fn ($user, $model) => $this->service->complete($user, $model));
    }

    public function cancel(Request $request, string $room): JsonResponse
    {
        return $this->transition($request, $room, fn ($user, $model) => $this->service->cancel($user, $model));
    }

    public function join(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'token' => ['required', 'string', 'max:512'],
        ]);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($this->service->joinByToken($request->user(), $validated['token']), $request->user()),
        ]));
    }

    public function leave(Request $request, string $room): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel) {
            $this->service->leave($request->user(), $roomModel);

            return response()->json(['data' => $this->service->present($roomModel->fresh(), $request->user())]);
        });
    }

    public function rotateInvite(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'invite_expires_at' => ['sometimes', 'nullable', 'date', 'after:now'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel, $validated) {
            $token = $this->service->rotateInvite($request->user(), $roomModel, $validated['invite_expires_at'] ?? null);

            return response()->json(['data' => [
                'invite_token' => $token,
                'invite_url' => $this->service->inviteUrl($token),
                'invite_expires_at' => $roomModel->fresh()->invite_expires_at?->toIso8601String(),
            ]]);
        });
    }

    private function transition(Request $request, string $room, Closure $action): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($action($request->user(), $roomModel), $request->user()),
        ]));
    }

    private function resolveRoom(string $id): TripRoom
    {
        if (! Str::isUuid($id)) {
            abort(404);
        }
        $room = TripRoom::whereKey($id)->first();
        if ($room === null) {
            abort(404);
        }

        return $room;
    }

    private function handle(Closure $action): JsonResponse
    {
        try {
            return $action();
        } catch (TripRoomDomainException $error) {
            return response()->json(['code' => $error->errorCode, 'message' => $error->getMessage()], $error->status);
        } catch (\Throwable $error) {
            report($error);

            return response()->json(['code' => 'server_error', 'message' => 'Something went wrong.'], 500);
        }
    }
}
