<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserOnboardingState extends Model
{
    protected $table = 'user_onboarding_states';

    protected $primaryKey = 'user_id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = ['user_id', 'current_step', 'completed_at'];

    protected function casts(): array
    {
        return ['completed_at' => 'datetime'];
    }
}
