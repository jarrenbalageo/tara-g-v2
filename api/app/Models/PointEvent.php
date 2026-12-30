<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PointEvent extends Model
{
    use HasUuids;

    protected $fillable = [
        'user_id', 'destination_id', 'checkin_id', 'period_id', 'award_month',
        'event_type', 'points', 'reverses_event_id', 'reason', 'created_by_user_id',
    ];

    protected function casts(): array
    {
        return [
            'award_month' => 'date',
            'points' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function checkin(): BelongsTo
    {
        return $this->belongsTo(UserCheckin::class, 'checkin_id');
    }

    public function period(): BelongsTo
    {
        return $this->belongsTo(LeaderboardPeriod::class, 'period_id');
    }
}
