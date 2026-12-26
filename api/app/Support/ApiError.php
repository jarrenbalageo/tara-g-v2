<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;

class ApiError
{
    public static function json(string $code, string $message, int $status, string $requestId, ?array $errors = null): JsonResponse
    {
        $payload = [
            'code' => $code,
            'message' => $message,
            'request_id' => $requestId,
        ];

        if ($errors !== null) {
            $payload['errors'] = $errors;
        }

        return response()->json($payload, $status);
    }
}
