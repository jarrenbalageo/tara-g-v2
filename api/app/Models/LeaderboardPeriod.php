<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

class LeaderboardPeriod extends Model
{
    use HasUuids;

    protected $fillable = ['kind', 'starts_at', 'ends_at'];

    protected function casts(): array
    {
        return [
            'starts_at' => 'datetime',
            'ends_at' => 'datetime',
        ];
    }

    public static function monthFor($at): self
    {
        $start = $at->copy()->startOfMonth();

        return static::firstOrCreate(
            ['kind' => 'month', 'starts_at' => $start],
            ['ends_at' => $start->copy()->addMonth()],
        );
    }
}
