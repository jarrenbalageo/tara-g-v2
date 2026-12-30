<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\TripRoomDomainException;
use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\TripRoomService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class UserBlockController extends Controller
{
    public function __construct(private readonly TripRoomService $service) {}

    public function store(Request $request, string $user): JsonResponse
    {
        $blocked = $this->resolveUser($user);

        return $this->handle(function () use ($request, $blocked) {
            $this->service->block($request->user(), $blocked->id);

            return response()->json(['data' => ['blocked_user_id' => $blocked->id, 'blocked' => true]], 201);
        });
    }

    public function destroy(Request $request, string $user, string $blocked): JsonResponse
    {
        $target = $this->resolveUser($blocked);

        return $this->handle(function () use ($request, $target) {
            $this->service->unblock($request->user(), $target->id);

            return response()->json(['data' => ['blocked_user_id' => $target->id, 'blocked' => false]]);
        });
    }

    private function resolveUser(string $id): User
    {
        if (! Str::isUuid($id)) {
            abort(404);
        }
        $user = User::whereKey($id)->first();
        if ($user === null) {
            abort(404);
        }

        return $user;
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
