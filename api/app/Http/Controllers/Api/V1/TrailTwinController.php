<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\TrailTwinDomainException;
use App\Http\Controllers\Controller;
use App\Services\TrailTwinService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class TrailTwinController extends Controller
{
    public function __construct(private readonly TrailTwinService $service) {}

    public function showTwin(Request $request, string $period): JsonResponse
    {
        return $this->handle(fn () => response()->json([
            'data' => $this->service->getTwin($request->user(), $period),
        ]));
    }

    public function showRecap(Request $request, string $period): JsonResponse
    {
        return $this->handle(fn () => response()->json([
            'data' => $this->service->getRecap($request->user(), $period),
        ]));
    }

    public function createShare(Request $request, string $period): JsonResponse
    {
        return $this->handle(fn () => response()->json([
            'data' => $this->service->createShare($request->user(), $period),
        ], 201));
    }

    public function showShared(string $token): JsonResponse
    {
        return $this->handle(fn () => response()->json([
            'data' => $this->service->resolveShare($token),
        ]));
    }

    public function sharePage(string $token): Response
    {
        $share = null;
        $status = 200;
        try {
            $share = $this->service->resolveShare($token);
        } catch (TrailTwinDomainException $error) {
            $status = $error->status;
        } catch (\Throwable $error) {
            report($error);
            $status = 500;
        }

        return response()->view('recap-share', ['share' => $share], $status)
            ->header('Cache-Control', 'no-store')
            ->header('X-Robots-Tag', 'noindex');
    }

    public function updatePrivacy(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'trail_twin_opt_in' => ['sometimes', 'boolean'],
            'public_recaps' => ['sometimes', 'boolean'],
        ]);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->updatePrivacy($request->user(), $validated),
        ]));
    }

    private function handle(Closure $action): JsonResponse
    {
        try {
            return $action();
        } catch (TrailTwinDomainException $error) {
            return response()->json(['code' => $error->errorCode, 'message' => $error->getMessage()], $error->status);
        } catch (\Throwable $error) {
            report($error);

            return response()->json(['code' => 'server_error', 'message' => 'Something went wrong.'], 500);
        }
    }
}
