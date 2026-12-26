<?php

use App\Http\Controllers\Api\V1\HealthController;
use Illuminate\Support\Facades\Route;

Route::get('/health', [HealthController::class, 'show']);

Route::get('/private-check', function () {
    return response()->json([
        'data' => ['ok' => true],
    ]);
})->middleware('auth:sanctum');
