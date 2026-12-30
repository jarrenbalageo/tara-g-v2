<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TripRoomAddon extends Model
{
    use HasUuids;

    public const UPDATED_AT = null;

    protected $fillable = ['room_id', 'name', 'capacity', 'is_active'];

    protected function casts(): array
    {
        return [
            'capacity' => 'integer',
            'is_active' => 'boolean',
            'created_at' => 'datetime',
        ];
    }

    public function room(): BelongsTo
    {
        return $this->belongsTo(TripRoom::class, 'room_id');
    }

    public function selections(): HasMany
    {
        return $this->hasMany(TripRoomMemberAddon::class, 'addon_id');
    }
}
