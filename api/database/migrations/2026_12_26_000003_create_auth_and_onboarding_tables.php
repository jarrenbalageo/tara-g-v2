<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // 00-01-onboarding.sql already wraps DDL in BEGIN/COMMIT.
    public $withinTransaction = false;

    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->timestampTz('terms_accepted_at')->nullable();
            $table->string('terms_version', 32)->nullable();
        });

        DB::unprepared(file_get_contents(dirname(base_path()).'/database/schema/00-01-onboarding.sql'));
    }

    public function down(): void
    {
        Schema::dropIfExists('user_difficulty_preferences');
        Schema::dropIfExists('user_category_preferences');
        Schema::dropIfExists('user_onboarding_states');
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['terms_accepted_at', 'terms_version']);
        });
    }
};
