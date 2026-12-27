<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DestinationTrail extends Model
{
    use HasUuids;

    protected $fillable = [
        'destination_id',
        'name',
        'path',
        'distance_m',
        'source',
        'source_ref',
        'is_main',
        'difficulty',
        'access_status',
        'access_status_source_url',
        'access_status_checked_at',
        'registration_required',
        'registration_note',
        'guide_required',
        'fees_text',
        'curated_fields',
    ];

    protected function casts(): array
    {
        return [
            'distance_m' => 'integer',
            'is_main' => 'boolean',
            'access_status_checked_at' => 'datetime',
            'registration_required' => 'boolean',
            'guide_required' => 'boolean',
        ];
    }

    public function destination(): BelongsTo
    {
        return $this->belongsTo(Destination::class);
    }
}
