<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;

class ApiError
{
    public static function json(string $code, string $message, int $status, string $requestId): JsonResponse
    {
        return response()->json([
            'code' => $code,
            'message' => $message,
            'request_id' => $requestId,
        ], $status);
    }
}
