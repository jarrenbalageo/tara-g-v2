<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class QuarterlyRecap extends Model
{
    use HasUuids;

    public const UPDATED_AT = null;

    protected $table = 'quarterly_recaps';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'period_id',
        'user_id',
        'payload_version',
        'payload',
        'share_token_digest',
        'share_expires_at',
        'share_card_path',
        'share_card_status',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'payload' => 'array',
            'share_expires_at' => 'datetime',
            'created_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function period(): BelongsTo
    {
        return $this->belongsTo(LeaderboardPeriod::class, 'period_id');
    }
}
