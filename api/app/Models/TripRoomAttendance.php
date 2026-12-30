<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TripRoomAttendance extends Model
{
    protected $table = 'trip_room_attendance';

    public $timestamps = false;

    public $incrementing = false;

    protected $primaryKey = 'room_id';

    protected $keyType = 'string';

    protected $fillable = ['room_id', 'user_id', 'status', 'confirmed_at', 'checkin_id'];

    protected function casts(): array
    {
        return ['confirmed_at' => 'datetime'];
    }

    public function room(): BelongsTo
    {
        return $this->belongsTo(TripRoom::class, 'room_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function checkin(): BelongsTo
    {
        return $this->belongsTo(UserCheckin::class, 'checkin_id');
    }
}
