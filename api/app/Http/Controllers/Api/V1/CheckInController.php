<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\UserCheckin;
use App\Services\TrackRecordService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CheckInController extends Controller
{
    public function storeManual(Request $request, TrackRecordService $service): JsonResponse
    {
        $data = $request->validate([
            'destination_id' => ['required', 'uuid', Rule::exists('destinations', 'id')->where('status', 'verified')],
            'logged_at' => ['nullable', 'date'],
            'idempotency_key' => ['required', 'uuid'],
        ]);

        $checkin = $service->logManual($request->user(), $data)->load('destination');

        return response()->json(['data' => TrackRecordService::present($checkin)], 201);
    }

    public function storeGps(Request $request, TrackRecordService $service): JsonResponse
    {
        $data = $request->validate([
            'destination_id' => ['required', 'uuid', Rule::exists('destinations', 'id')->where('status', 'verified')],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'accuracy_m' => ['required', 'numeric', 'between:0,100'],
            'gps_fix_at' => ['required', 'date'],
            'device_at' => ['nullable', 'date'],
            'logged_at' => ['nullable', 'date'],
            'is_mock' => ['nullable', 'boolean'],
            'device_compromised' => ['nullable', 'boolean'],
            'fix_count' => ['nullable', 'integer', 'min:1'],
            'dwell_seconds' => ['nullable', 'integer', 'min:0'],
            'idempotency_key' => ['required', 'uuid'],
        ]);

        $checkin = $service->submitGps($request->user(), $data)->load('destination');

        return response()->json(['data' => TrackRecordService::present($checkin)], 201);
    }
}
