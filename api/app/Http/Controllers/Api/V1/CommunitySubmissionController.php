<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\CommunitySiteDomainException;
use App\Http\Controllers\Controller;
use App\Models\DestinationSubmission;
use App\Services\CommunitySiteService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class CommunitySubmissionController extends Controller
{
    public function __construct(private readonly CommunitySiteService $service) {}

    public function nearby(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'category' => ['required', 'string', Rule::in(CommunitySiteService::CATEGORIES)],
        ]);

        return response()->json([
            'data' => $this->service->nearbyCandidates(
                (float) $validated['latitude'],
                (float) $validated['longitude'],
                $validated['category'],
                null,
                $request->user(),
            ),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:160'],
            'category' => ['required', 'string', Rule::in(CommunitySiteService::CATEGORIES)],
            'region' => ['required', 'string', Rule::in(CommunitySiteService::REGIONS)],
            'province' => ['sometimes', 'nullable', 'string', 'max:120'],
            'municipality' => ['sometimes', 'nullable', 'string', 'max:120'],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'elevation_m' => ['sometimes', 'nullable', 'integer', 'between:-500,9000'],
            'notes' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'difficulty' => ['sometimes', 'nullable', 'string', Rule::in(['minor', 'major', 'technical'])],
            'registration_required' => ['sometimes', 'nullable', 'boolean'],
            'registration_note' => ['sometimes', 'nullable', 'string', 'max:500'],
            'guide_required' => ['sometimes', 'nullable', 'boolean'],
            'fees_text' => ['sometimes', 'nullable', 'string', 'max:500'],
            'access_status' => ['sometimes', 'nullable', 'string', Rule::in(['open', 'closed', 'unknown'])],
            'access_status_source_url' => ['sometimes', 'nullable', 'url', 'max:500'],
            'access_status_checked_at' => ['sometimes', 'nullable', 'date'],
            'gpx' => ['sometimes', 'nullable', 'file', 'max:5120', 'extensions:gpx,xml'],
            'idempotency_key' => ['sometimes', 'nullable', 'uuid'],
        ]);

        return $this->handle(function () use ($request, $validated) {
            $submission = $this->service->create($request->user(), $validated, $request->file('gpx'));

            return response()->json(['data' => $this->service->present($submission)], 201);
        });
    }

    public function mine(Request $request): JsonResponse
    {
        $rows = $this->service->mySubmissions($request->user());

        return response()->json([
            'data' => $rows->map(fn (DestinationSubmission $s) => $this->service->present($s))->all(),
        ]);
    }

    public function show(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        if ($model->submitted_by_user_id !== $request->user()->id && ! $request->user()->is_admin) {
            return response()->json(['code' => 'forbidden', 'message' => 'Not allowed to view this submission.'], 403);
        }

        return response()->json(['data' => $this->service->present($model)]);
    }

    public function withdraw(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        $validated = $request->validate([
            'reason' => ['sometimes', 'nullable', 'string', 'max:500'],
        ]);

        return $this->handle(function () use ($request, $model, $validated) {
            $updated = $this->service->withdraw(
                $request->user(),
                $model,
                $validated['reason'] ?? 'Withdrawn by submitter',
            );

            return response()->json(['data' => $this->service->present($updated)]);
        });
    }

    public function verify(Request $request, string $submission): JsonResponse
    {
        $model = $this->resolve($submission);
        $validated = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'accuracy_m' => ['required', 'numeric', 'between:0,100'],
            'is_mock' => ['sometimes', 'nullable', 'boolean'],
        ]);

        return $this->handle(function () use ($request, $model, $validated) {
            $verification = $this->service->recordVerification(
                $request->user(),
                $model,
                (float) $validated['latitude'],
                (float) $validated['longitude'],
                (float) $validated['accuracy_m'],
                (bool) ($validated['is_mock'] ?? false),
            );

            return response()->json([
                'data' => [
                    'id' => $verification->id,
                    'submission_id' => $verification->submission_id,
                    'distance_m' => $verification->distance_m,
                    'verified_at' => $verification->verified_at?->toIso8601String(),
                ],
            ], 201);
        });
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
