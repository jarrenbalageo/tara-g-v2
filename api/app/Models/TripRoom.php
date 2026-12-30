<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TripRoom extends Model
{
    use HasUuids;

    protected $fillable = [
        'host_user_id',
        'destination_id',
        'title',
        'target_at',
        'max_slots',
        'status',
        'invite_token_digest',
        'invite_expires_at',
        'completed_at',
        'cancelled_at',
    ];

    protected $hidden = ['invite_token_digest'];

    protected function casts(): array
    {
        return [
            'target_at' => 'datetime',
            'invite_expires_at' => 'datetime',
            'completed_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'max_slots' => 'integer',
        ];
    }

    public function host(): BelongsTo
    {
        return $this->belongsTo(User::class, 'host_user_id');
    }

    public function destination(): BelongsTo
    {
        return $this->belongsTo(Destination::class);
    }

    public function members(): HasMany
    {
        return $this->hasMany(TripRoomMember::class, 'room_id');
    }

    public function addons(): HasMany
    {
        return $this->hasMany(TripRoomAddon::class, 'room_id');
    }

    public function attendance(): HasMany
    {
        return $this->hasMany(TripRoomAttendance::class, 'room_id');
    }
}
