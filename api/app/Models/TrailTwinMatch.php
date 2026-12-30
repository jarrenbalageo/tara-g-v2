<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TrailTwinMatch extends Model
{
    use HasUuids;

    public const UPDATED_AT = null;

    protected $table = 'trail_twin_matches';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'period_id',
        'algorithm_version',
        'match_score',
        'explanation',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'match_score' => 'float',
            'explanation' => 'array',
            'created_at' => 'datetime',
        ];
    }

    public function members(): HasMany
    {
        return $this->hasMany(TrailTwinMatchMember::class, 'match_id');
    }
}
