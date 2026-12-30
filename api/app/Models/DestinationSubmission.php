<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DestinationSubmission extends Model
{
    use HasUuids;

    protected $table = 'destination_submissions';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'submitted_by_user_id',
        'name',
        'category',
        'region',
        'province',
        'municipality',
        'location',
        'elevation_m',
        'notes',
        'difficulty',
        'registration_required',
        'registration_note',
        'guide_required',
        'fees_text',
        'access_status',
        'access_status_source_url',
        'access_status_checked_at',
        'gpx_path',
        'gpx_status',
        'gpx_error',
        'gpx_distance_m',
        'gpx_parsed_path',
        'status',
        'possible_duplicate_destination_id',
        'promoted_destination_id',
        'decided_at',
        'idempotency_key',
    ];

    protected function casts(): array
    {
        return [
            'elevation_m' => 'integer',
            'gpx_distance_m' => 'integer',
            'registration_required' => 'boolean',
            'guide_required' => 'boolean',
            'access_status_checked_at' => 'datetime',
            'decided_at' => 'datetime',
            'created_at' => 'datetime',
            'updated_at' => 'datetime',
        ];
    }

    public function submitter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'submitted_by_user_id');
    }

    public function possibleDuplicate(): BelongsTo
    {
        return $this->belongsTo(Destination::class, 'possible_duplicate_destination_id');
    }

    public function promotedDestination(): BelongsTo
    {
        return $this->belongsTo(Destination::class, 'promoted_destination_id');
    }

    public function moderationEvents(): HasMany
    {
        return $this->hasMany(SubmissionModerationEvent::class, 'submission_id');
    }

    public function verifications(): HasMany
    {
        return $this->hasMany(SubmissionVerification::class, 'submission_id');
    }
}
