<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class UserCheckin extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'user_id', 'destination_id', 'trail_id', 'method', 'verification_status',
        'logged_at', 'verified_at', 'uploaded_at', 'distance_m', 'claim_radius_m',
        'awarded_points', 'idempotency_key', 'rejection_code', 'review_reason',
        'reviewed_at', 'reviewed_by_user_id',
    ];

    protected function casts(): array
    {
        return [
            'logged_at' => 'datetime',
            'verified_at' => 'datetime',
            'uploaded_at' => 'datetime',
            'reviewed_at' => 'datetime',
            'distance_m' => 'float',
            'claim_radius_m' => 'integer',
            'awarded_points' => 'integer',
        ];
    }

    public function destination(): BelongsTo
    {
        return $this->belongsTo(Destination::class);
    }

    public function trail(): BelongsTo
    {
        return $this->belongsTo(DestinationTrail::class, 'trail_id');
    }

    public function evidence(): HasOne
    {
        return $this->hasOne(CheckinGpsEvidence::class, 'checkin_id');
    }

    public function pointEvent(): HasOne
    {
        return $this->hasOne(PointEvent::class, 'checkin_id')->where('event_type', 'award');
    }
}
