<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TripRoomMemberAddon extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $primaryKey = 'addon_id';

    protected $keyType = 'string';

    protected $fillable = ['addon_id', 'room_id', 'user_id', 'selected_at'];

    protected function casts(): array
    {
        return ['selected_at' => 'datetime'];
    }
}
