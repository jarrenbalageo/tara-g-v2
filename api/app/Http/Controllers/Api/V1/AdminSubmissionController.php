<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\CommunitySiteDomainException;
use App\Http\Controllers\Controller;
use App\Models\DestinationSubmission;
use App\Models\SubmissionModerationEvent;
use App\Services\CommunitySiteService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AdminSubmissionController extends Controller
{
    public function __construct(private readonly CommunitySiteService $service) {}

    public function index(Request $request): JsonResponse
    {
        if (! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Only moderators can do that.'], 403);
        }
        $status = $request->query('status');
        if ($status !== null && ! in_array($status, ['pending', 'in_review', 'approved', 'rejected', 'withdrawn'], true)) {
            return response()->json(['code' => 'validation', 'message' => 'Invalid status filter.'], 422);
        }

        $rows = $this->service->adminQueue($status);

        return response()->json([
            'data' => $rows->map(fn (DestinationSubmission $s) => $this->service->present($s))->all(),
        ]);
    }

    public function nearby(Request $request, string $submission): JsonResponse
    {
        if (! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Only moderators can do that.'], 403);
        }
        $model = $this->resolve($submission);
        $coords = DB::selectOne(
            'SELECT ST_Y(location::geometry) AS lat, ST_X(location::geometry) AS lng
             FROM destination_submissions WHERE id = ?',
            [$model->id],
        );

        return response()->json([
            'data' => $this->service->nearbyCandidates(
                (float) $coords->lat,
                (float) $coords->lng,
                $model->category,
                $model->id,
                $request->user(),
            ),
        ]);
    }

    public function events(Request $request, string $submission): JsonResponse
    {
        if (! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Only moderators can do that.'], 403);
        }
        $model = $this->resolve($submission);
        $events = $model->moderationEvents()->orderBy('created_at')->orderBy('id')->get();

        return response()->json([
            'data' => $events->map(fn (SubmissionModerationEvent $e) => [
                'id' => $e->id,
                'actor_user_id' => $e->actor_user_id,
                'from_status' => $e->from_status,
                'to_status' => $e->to_status,
                'reason' => $e->reason,
                'created_at' => $e->created_at?->toIso8601String(),
            ])->all(),
        ]);
    }

    public function review(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        $validated = $request->validate([
            'reason' => ['required', 'string', 'max:500'],
        ]);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($this->service->markInReview($request->user(), $model, $validated['reason'])),
        ]));
    }

    public function approve(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        $validated = $request->validate([
            'reason' => ['required', 'string', 'max:500'],
            'difficulty' => ['sometimes', 'nullable', 'string', Rule::in(['minor', 'major', 'technical'])],
        ]);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($this->service->approve($request->user(), $model, $validated['reason'], $validated['difficulty'] ?? null)),
        ]));
    }

    public function reject(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        $validated = $request->validate([
            'reason' => ['required', 'string', 'max:500'],
        ]);

        return $this->handle(fn () => response()->json([
            'data' => $this->service->present($this->service->reject($request->user(), $model, $validated['reason'])),
        ]));
    }

    private function resolve(string $id): DestinationSubmission
    {
        if (! Str::isUuid($id)) {
            abort(404);
        }
        $model = DestinationSubmission::whereKey($id)->first();
        if ($model === null) {
            abort(404);
        }

        return $model;
    }

    private function handle(Closure $action): JsonResponse
    {
        try {
            return $action();
        } catch (CommunitySiteDomainException $error) {
            return response()->json(['code' => $error->errorCode, 'message' => $error->getMessage()], $error->status);
        } catch (\Throwable $error) {
            report($error);

            return response()->json(['code' => 'server_error', 'message' => 'Something went wrong.'], 500);
        }
    }
}
