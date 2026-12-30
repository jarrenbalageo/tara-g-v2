<?php

use App\Http\Controllers\Api\V1\AdminCheckInController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CheckInController;
use App\Http\Controllers\Api\V1\DestinationController;
use App\Http\Controllers\Api\V1\DiscoveryController;
use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\LeaderboardController;
use App\Http\Controllers\Api\V1\MeController;
use App\Http\Controllers\Api\V1\MyCheckInsController;
use App\Http\Middleware\EnsureAccountIsActive;
use Illuminate\Support\Facades\Route;

Route::get('/health', [HealthController::class, 'show']);
Route::get('/destinations', [DestinationController::class, 'index']);
Route::get('/destinations/{destination}', [DestinationController::class, 'show']);
Route::post('/discovery/pick', [DiscoveryController::class, 'pick'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::put('/me/saved-destinations/{destination}', [DiscoveryController::class, 'save'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::delete('/me/saved-destinations/{destination}', [DiscoveryController::class, 'unsave'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/me/saved-destinations', [DiscoveryController::class, 'saved'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:auth');
Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:auth');
Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:auth');
Route::post('/auth/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:auth');
Route::post('/auth/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');
Route::post('/auth/logout-all', [AuthController::class, 'logoutAll'])->middleware('auth:sanctum');
Route::get('/me', [MeController::class, 'show'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::put('/me/onboarding', [MeController::class, 'updateOnboarding'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/check-ins/manual', [CheckInController::class, 'storeManual'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/check-ins/gps', [CheckInController::class, 'storeGps'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/me/check-ins', [MyCheckInsController::class, 'index'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/me/stats', [MyCheckInsController::class, 'stats'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/check-ins/{checkIn}/approve', [AdminCheckInController::class, 'approve'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/check-ins/{checkIn}/reject', [AdminCheckInController::class, 'reject'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/leaderboards/{period}', [LeaderboardController::class, 'index'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/leaderboards/{period}/me', [LeaderboardController::class, 'me'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/leaderboards/adjustments', [LeaderboardController::class, 'adjust'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);

Route::get('/private-check', function () {
    return response()->json([
        'data' => ['ok' => true],
    ]);
})->middleware('auth:sanctum');
