<?php

namespace App\Http\Controllers\Api\V1;

use App\Actions\SyncOnboardingPreferences;
use App\Http\Controllers\Controller;
use App\Http\Requests\SyncOnboardingRequest;
use App\Http\Resources\MeResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MeController extends Controller
{
    public function show(Request $request)
    {
        $user = $request->user()->load('profile');

        return response()->json(['data' => new MeResource($user)]);
    }

    public function updateOnboarding(SyncOnboardingRequest $request, SyncOnboardingPreferences $sync)
    {
        $user = $request->user();

        DB::transaction(function () use ($user, $request, $sync) {
            $sync->handle($user, $request->validated());
        });

        $user = $user->fresh(['profile']);

        return response()->json(['data' => new MeResource($user)]);
    }
}
