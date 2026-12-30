<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\TripRoomDomainException;
use App\Http\Controllers\Controller;
use App\Models\TripRoom;
use App\Models\TripRoomAddon;
use App\Services\TripRoomService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class TripRoomMemberController extends Controller
{
    public function __construct(private readonly TripRoomService $service) {}

    public function members(Request $request, string $room): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel) {
            if (! $this->service->isJoinedMember($roomModel, $request->user()->id)) {
                throw new TripRoomDomainException('forbidden', 'Only room members can view members.', 403);
            }
            $data = $this->service->present($roomModel, $request->user());

            return response()->json(['data' => $data['members']]);
        });
    }

    public function storeAddon(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:80'],
            'capacity' => ['sometimes', 'nullable', 'integer', 'min:1'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel, $validated) {
            $addon = $this->service->addAddon($request->user(), $roomModel, $validated);

            return response()->json(['data' => $this->presentAddon($addon, $request->user())], 201);
        });
    }

    public function updateAddon(Request $request, string $room, string $addon): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['sometimes', 'string', 'max:80'],
            'capacity' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'is_active' => ['sometimes', 'boolean'],
        ]);
        $roomModel = $this->resolveRoom($room);
        $addonModel = $this->resolveAddon($roomModel, $addon);

        return $this->handle(function () use ($request, $roomModel, $addonModel, $validated) {
            $updated = $this->service->updateAddon($request->user(), $roomModel, $addonModel, $validated);

            return response()->json(['data' => $this->presentAddon($updated, $request->user())]);
        });
    }

    public function selectAddon(Request $request, string $room, string $addon): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);
        $addonModel = $this->resolveAddon($roomModel, $addon);

        return $this->handle(function () use ($request, $roomModel, $addonModel) {
            $this->service->selectAddon($request->user(), $roomModel, $addonModel);

            return response()->json(['data' => $this->service->present($roomModel->fresh(), $request->user())]);
        });
    }

    public function deselectAddon(Request $request, string $room, string $addon): JsonResponse
    {
        $roomModel = $this->resolveRoom($room);
        $addonModel = $this->resolveAddon($roomModel, $addon);

        return $this->handle(function () use ($request, $roomModel, $addonModel) {
            $this->service->deselectAddon($request->user(), $roomModel, $addonModel);

            return response()->json(['data' => $this->service->present($roomModel->fresh(), $request->user())]);
        });
    }

    public function markAttendance(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'uuid', 'exists:users,id'],
            'status' => ['required', 'in:attended,absent'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel, $validated) {
            $attendance = $this->service->markAttendance($request->user(), $roomModel, $validated['user_id'], $validated['status']);

            return response()->json(['data' => [
                'user_id' => $attendance->user_id,
                'status' => $attendance->status,
                'confirmed_at' => $attendance->confirmed_at?->toIso8601String(),
                'checkin_id' => $attendance->checkin_id,
            ]]);
        });
    }

    public function confirmAttendance(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'checkin_id' => ['sometimes', 'nullable', 'uuid'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel, $validated) {
            $attendance = $this->service->confirmAttendance($request->user(), $roomModel, $validated['checkin_id'] ?? null);

            return response()->json(['data' => [
                'user_id' => $attendance->user_id,
                'status' => $attendance->status,
                'confirmed_at' => $attendance->confirmed_at?->toIso8601String(),
                'checkin_id' => $attendance->checkin_id,
            ]]);
        });
    }

    public function report(Request $request, string $room): JsonResponse
    {
        $validated = $request->validate([
            'reported_user_id' => ['required', 'uuid', 'exists:users,id'],
            'reason' => ['required', 'string', 'min:3', 'max:1000'],
        ]);
        $roomModel = $this->resolveRoom($room);

        return $this->handle(function () use ($request, $roomModel, $validated) {
            $report = $this->service->report($request->user(), $roomModel, $validated['reported_user_id'], $validated['reason']);

            return response()->json(['data' => [
                'id' => $report->id,
                'status' => $report->status,
            ]], 201);
        });
    }

    private function presentAddon(TripRoomAddon $addon, $user): array
    {
        return [
            'id' => $addon->id,
            'name' => $addon->name,
            'capacity' => $addon->capacity,
            'is_active' => (bool) $addon->is_active,
            'selected_count' => $addon->selections()->count(),
            'selected_by_me' => $addon->selections()->where('user_id', $user->id)->exists(),
        ];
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

    private function resolveAddon(TripRoom $room, string $id): TripRoomAddon
    {
        if (! Str::isUuid($id)) {
            abort(404);
        }
        $addon = TripRoomAddon::whereKey($id)->where('room_id', $room->id)->first();
        if ($addon === null) {
            abort(404);
        }

        return $addon;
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
