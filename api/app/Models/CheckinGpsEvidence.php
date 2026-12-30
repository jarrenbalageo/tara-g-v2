<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CheckinGpsEvidence extends Model
{
    protected $table = 'checkin_gps_evidence';

    public $incrementing = false;

    protected $primaryKey = 'checkin_id';

    protected $keyType = 'string';

    public const UPDATED_AT = null;

    protected $fillable = [
        'checkin_id', 'latitude', 'longitude', 'accuracy_m', 'captured_at', 'device_at',
        'uploaded_at', 'is_mock', 'device_compromised', 'fix_count', 'dwell_seconds', 'expires_at',
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'accuracy_m' => 'float',
            'captured_at' => 'datetime',
            'device_at' => 'datetime',
            'uploaded_at' => 'datetime',
            'expires_at' => 'datetime',
            'is_mock' => 'boolean',
            'device_compromised' => 'boolean',
            'fix_count' => 'integer',
            'dwell_seconds' => 'integer',
        ];
    }

    public function checkin(): BelongsTo
    {
        return $this->belongsTo(UserCheckin::class, 'checkin_id');
    }
}
