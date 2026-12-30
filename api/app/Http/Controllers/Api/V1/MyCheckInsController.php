<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\TrackRecordService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MyCheckInsController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $rows = $request->user()->checkins()
            ->with('destination:id,name')
            ->orderByDesc('logged_at')
            ->orderByDesc('id')
            ->limit(50)
            ->get();

        return response()->json([
            'data' => $rows->map(fn ($checkin) => TrackRecordService::present($checkin))->values()->all(),
        ]);
    }

    public function stats(Request $request, TrackRecordService $service): JsonResponse
    {
        return response()->json(['data' => $service->stats($request->user())]);
    }
}
