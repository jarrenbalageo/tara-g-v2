<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SubmissionVerification extends Model
{
    use HasUuids;

    protected $table = 'submission_verifications';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'submission_id',
        'user_id',
        'captured_location',
        'accuracy_m',
        'distance_m',
        'verified_at',
    ];

    protected function casts(): array
    {
        return [
            'accuracy_m' => 'float',
            'distance_m' => 'float',
            'verified_at' => 'datetime',
        ];
    }

    public function submission(): BelongsTo
    {
        return $this->belongsTo(DestinationSubmission::class, 'submission_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
