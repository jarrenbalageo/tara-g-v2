<?php

use App\Http\Controllers\Api\V1\AdminCheckInController;
use App\Http\Controllers\Api\V1\AdminSubmissionController;
use App\Http\Controllers\Api\V1\AdminTripRoomReportController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CheckInController;
use App\Http\Controllers\Api\V1\CommunitySubmissionController;
use App\Http\Controllers\Api\V1\TrailTwinController;
use App\Http\Controllers\Api\V1\DestinationController;
use App\Http\Controllers\Api\V1\DiscoveryController;
use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\LeaderboardController;
use App\Http\Controllers\Api\V1\MeController;
use App\Http\Controllers\Api\V1\MyCheckInsController;
use App\Http\Controllers\Api\V1\TripRoomController;
use App\Http\Controllers\Api\V1\TripRoomMemberController;
use App\Http\Controllers\Api\V1\UserBlockController;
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
Route::post('/trip-rooms/join', [TripRoomController::class, 'join'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms', [TripRoomController::class, 'store'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/trip-rooms', [TripRoomController::class, 'index'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/trip-rooms/{room}', [TripRoomController::class, 'show'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::patch('/trip-rooms/{room}', [TripRoomController::class, 'update'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/lock', [TripRoomController::class, 'lock'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/complete', [TripRoomController::class, 'complete'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/cancel', [TripRoomController::class, 'cancel'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/leave', [TripRoomController::class, 'leave'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/invite/rotate', [TripRoomController::class, 'rotateInvite'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/trip-rooms/{room}/members', [TripRoomMemberController::class, 'members'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/addons', [TripRoomMemberController::class, 'storeAddon'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::patch('/trip-rooms/{room}/addons/{addon}', [TripRoomMemberController::class, 'updateAddon'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/addons/{addon}/select', [TripRoomMemberController::class, 'selectAddon'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::delete('/trip-rooms/{room}/addons/{addon}/select', [TripRoomMemberController::class, 'deselectAddon'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/attendance', [TripRoomMemberController::class, 'markAttendance'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/attendance/confirm', [TripRoomMemberController::class, 'confirmAttendance'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/trip-rooms/{room}/reports', [TripRoomMemberController::class, 'report'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/users/{user}/blocks', [UserBlockController::class, 'store'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::delete('/users/{user}/blocks/{blocked}', [UserBlockController::class, 'destroy'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/admin/trip-room-reports', [AdminTripRoomReportController::class, 'index'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::patch('/admin/trip-room-reports/{report}', [AdminTripRoomReportController::class, 'update'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);

Route::get('/submissions/nearby', [CommunitySubmissionController::class, 'nearby'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/submissions', [CommunitySubmissionController::class, 'store'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/me/submissions', [CommunitySubmissionController::class, 'mine'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/submissions/{submission}', [CommunitySubmissionController::class, 'show'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/submissions/{submission}/withdraw', [CommunitySubmissionController::class, 'withdraw'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/submissions/{submission}/verifications', [CommunitySubmissionController::class, 'verify'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/admin/submissions', [AdminSubmissionController::class, 'index'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/admin/submissions/{submission}/nearby', [AdminSubmissionController::class, 'nearby'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/admin/submissions/{submission}/events', [AdminSubmissionController::class, 'events'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/submissions/{submission}/review', [AdminSubmissionController::class, 'review'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/submissions/{submission}/approve', [AdminSubmissionController::class, 'approve'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/admin/submissions/{submission}/reject', [AdminSubmissionController::class, 'reject'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);

Route::get('/me/trail-twin/{period}', [TrailTwinController::class, 'showTwin'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/me/recaps/{period}', [TrailTwinController::class, 'showRecap'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::post('/me/recaps/{period}/share', [TrailTwinController::class, 'createShare'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);
Route::get('/recaps/share/{token}', [TrailTwinController::class, 'showShared']);
Route::patch('/me/privacy', [TrailTwinController::class, 'updatePrivacy'])->middleware(['auth:sanctum', EnsureAccountIsActive::class]);

Route::get('/private-check', function () {
    return response()->json([
        'data' => ['ok' => true],
    ]);
})->middleware('auth:sanctum');
