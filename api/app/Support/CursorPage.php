<?php

namespace App\Support;

class CursorPage
{
    public static function make(array $data, ?string $nextCursor): array
    {
        return [
            'data' => $data,
            'meta' => ['next_cursor' => $nextCursor],
        ];
    }
}
