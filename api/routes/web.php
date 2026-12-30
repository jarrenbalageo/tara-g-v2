<?php

use App\Http\Controllers\Api\V1\TrailTwinController;
use App\Models\User;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/email/verify/{id}/{hash}', function (string $id, string $hash) {
    $user = User::query()->find($id);

    if ($user === null || ! hash_equals(sha1($user->getEmailForVerification()), $hash)) {
        abort(403);
    }

    if (! $user->hasVerifiedEmail()) {
        $user->markEmailAsVerified();
    }

    return response()->json(['data' => ['verified' => true]]);
})->middleware('signed')->name('verification.verify');

Route::get('/recaps/{token}', [TrailTwinController::class, 'sharePage']);
