<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LeaderboardEntry extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $fillable = [
        'snapshot_id',
        'user_id',
        'rank',
        'points',
        'verified_count',
        'last_point_at',
    ];

    protected function casts(): array
    {
        return [
            'rank' => 'integer',
            'points' => 'integer',
            'verified_count' => 'integer',
            'last_point_at' => 'datetime',
        ];
    }

    public function snapshot(): BelongsTo
    {
        return $this->belongsTo(LeaderboardSnapshot::class, 'snapshot_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
