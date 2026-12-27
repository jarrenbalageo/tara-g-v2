<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class Destination extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'name',
        'slug',
        'category',
        'difficulty',
        'region',
        'province',
        'municipality',
        'location',
        'elevation_m',
        'estimated_duration_minutes',
        'jump_off_name',
        'claim_radius_m',
        'base_points',
        'source',
        'source_ref',
        'status',
        'curated_fields',
        'created_by_user_id',
        'verified_at',
    ];

    protected function casts(): array
    {
        return [
            'elevation_m' => 'integer',
            'estimated_duration_minutes' => 'integer',
            'claim_radius_m' => 'integer',
            'base_points' => 'integer',
            'verified_at' => 'datetime',
        ];
    }

    public function mainTrail(): HasOne
    {
        return $this->hasOne(DestinationTrail::class)->where('is_main', true);
    }
}
