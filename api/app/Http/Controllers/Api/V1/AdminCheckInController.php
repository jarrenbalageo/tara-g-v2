<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\UserCheckin;
use App\Services\TrackRecordService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminCheckInController extends Controller
{
    public function approve(Request $request, string $checkIn, TrackRecordService $service): JsonResponse
    {
        $this->requireAdmin($request);
        $checkin = $service->approve($request->user(), $this->find($checkIn))->load('destination');

        return response()->json(['data' => TrackRecordService::present($checkin)]);
    }

    public function reject(Request $request, string $checkIn, TrackRecordService $service): JsonResponse
    {
        $this->requireAdmin($request);
        $data = $request->validate(['reason' => ['required', 'string', 'max:80']]);
        $checkin = $service->reject($request->user(), $this->find($checkIn), $data['reason'])->load('destination');

        return response()->json(['data' => TrackRecordService::present($checkin)]);
    }

    private function requireAdmin(Request $request): void
    {
        abort_unless((bool) $request->user()->is_admin, 403, 'Admin access required.');
    }

    private function find(string $id): UserCheckin
    {
        return UserCheckin::findOrFail($id);
    }
}
