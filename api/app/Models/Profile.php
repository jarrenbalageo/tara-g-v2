<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Profile extends Model
{
    protected $table = 'user_profiles';

    protected $primaryKey = 'user_id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'user_id',
        'display_name',
        'avatar_url',
        'home_region',
        'trail_twin_opt_in',
        'public_recaps',
    ];

    protected function casts(): array
    {
        return [
            'trail_twin_opt_in' => 'boolean',
            'public_recaps' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
