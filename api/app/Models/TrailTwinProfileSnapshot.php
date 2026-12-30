<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TrailTwinProfileSnapshot extends Model
{
    use HasUuids;

    public const UPDATED_AT = null;

    protected $table = 'trail_twin_profile_snapshots';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'period_id',
        'user_id',
        'algorithm_version',
        'visit_count',
        'verified_count',
        'total_elevation_m',
        'minor_count',
        'major_count',
        'technical_count',
        'activity_days',
        'preferred_regions',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'visit_count' => 'integer',
            'verified_count' => 'integer',
            'total_elevation_m' => 'integer',
            'minor_count' => 'integer',
            'major_count' => 'integer',
            'technical_count' => 'integer',
            'activity_days' => 'integer',
            'preferred_regions' => 'array',
            'created_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function period(): BelongsTo
    {
        return $this->belongsTo(LeaderboardPeriod::class, 'period_id');
    }
}
