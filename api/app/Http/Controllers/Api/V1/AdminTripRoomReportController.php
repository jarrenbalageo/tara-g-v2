<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\TripRoomReport;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class AdminTripRoomReportController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        if (! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Admin access required.'], 403);
        }

        $status = $request->query('status', 'pending');
        if (! in_array($status, ['pending', 'reviewed', 'dismissed'], true)) {
            return response()->json(['code' => 'validation', 'message' => 'Invalid status filter.'], 422);
        }

        $reports = TripRoomReport::with(['reporter.profile', 'reported.profile'])
            ->where('status', $status)
            ->orderBy('created_at')
            ->get();

        return response()->json(['data' => $reports->map(fn (TripRoomReport $r) => $this->present($r))->all()]);
    }

    public function update(Request $request, string $report): JsonResponse
    {
        if (! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Admin access required.'], 403);
        }
        if (! Str::isUuid($report)) {
            abort(404);
        }
        $model = TripRoomReport::whereKey($report)->first();
        if ($model === null) {
            abort(404);
        }

        $validated = $request->validate([
            'status' => ['required', 'in:reviewed,dismissed'],
        ]);

        $model->status = $validated['status'];
        $model->reviewed_at = CarbonImmutable::now('UTC');
        $model->reviewed_by_user_id = $request->user()->id;
        $model->save();
        $model->load(['reporter.profile', 'reported.profile']);

        return response()->json(['data' => $this->present($model)]);
    }

    private function present(TripRoomReport $report): array
    {
        return [
            'id' => $report->id,
            'room_id' => $report->room_id,
            'reason' => $report->reason,
            'status' => $report->status,
            'created_at' => $report->created_at?->toIso8601String(),
            'reviewed_at' => $report->reviewed_at?->toIso8601String(),
            'reporter' => [
                'user_id' => $report->reporter_user_id,
                'display_name' => $report->reporter?->profile?->display_name ?: 'Hiker',
            ],
            'reported' => [
                'user_id' => $report->reported_user_id,
                'display_name' => $report->reported?->profile?->display_name ?: 'Hiker',
            ],
        ];
    }
}
