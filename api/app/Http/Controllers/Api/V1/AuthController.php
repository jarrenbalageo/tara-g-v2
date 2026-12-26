<?php

namespace App\Http\Controllers\Api\V1;

use App\Actions\SyncOnboardingPreferences;
use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Resources\MeResource;
use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(RegisterRequest $request, SyncOnboardingPreferences $sync)
    {
        $data = $request->validated();

        if (User::query()->whereRaw('lower(email) = ?', [strtolower($data['email'])])->whereNull('deleted_at')->exists()) {
            throw ValidationException::withMessages(['email' => 'Could not create the account.']);
        }

        $user = DB::transaction(function () use ($data, $sync) {
            $user = User::query()->create([
                'email' => strtolower($data['email']),
                'password_hash' => Hash::make($data['password']),
                'location_evidence_consent_at' => now(),
                'terms_accepted_at' => now(),
                'terms_version' => '2026-12-26',
            ]);
            $user->profile()->create([
                'user_id' => $user->id,
                'display_name' => $data['display_name'],
            ]);
            $sync->handle($user, $data['onboarding'] ?? []);

            return $user->fresh(['profile']);
        });
        try {
            $user->sendEmailVerificationNotification();
        } catch (\Throwable $e) {
            Log::error('verification_email_failed', [
                'user_id' => $user->id,
                'exception' => $e::class,
            ]);
        }
        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json(['data' => ['token' => $token, 'user' => new MeResource($user)]], 201);
    }

    public function login(LoginRequest $request)
    {
        $data = $request->validated();
        $user = User::query()
            ->whereRaw('lower(email) = ?', [strtolower($data['email'])])
            ->whereNull('deleted_at')
            ->first();

        if (
            $user === null
            || in_array($user->status, ['suspended', 'deleted'], true)
            || ! Hash::check($data['password'], (string) $user->password_hash)
        ) {
            throw new AuthenticationException('Email or password is incorrect.');
        }

        $user->load('profile');
        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json(['data' => ['token' => $token, 'user' => new MeResource($user)]]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['data' => ['ok' => true]]);
    }
}
