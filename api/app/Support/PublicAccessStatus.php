<?php

namespace App\Support;

use Carbon\Carbon;

class PublicAccessStatus
{
    public static function from(?string $status, mixed $checkedAt): string
    {
        if ($checkedAt === null || $checkedAt === '') {
            return 'unknown';
        }
        $at = $checkedAt instanceof \DateTimeInterface
            ? Carbon::parse($checkedAt)
            : Carbon::parse((string) $checkedAt);
        if ($at->lt(now()->subDays(90))) {
            return 'unknown';
        }

        return in_array($status, ['open', 'closed', 'unknown'], true) ? $status : 'unknown';
    }
}
