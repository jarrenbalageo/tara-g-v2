<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TrailTwinMatchMember extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $table = 'trail_twin_match_members';

    protected $fillable = [
        'match_id',
        'period_id',
        'user_id',
    ];

    public function match(): BelongsTo
    {
        return $this->belongsTo(TrailTwinMatch::class, 'match_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
