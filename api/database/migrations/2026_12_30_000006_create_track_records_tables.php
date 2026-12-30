<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('users', 'is_admin')) {
            Schema::table('users', fn (Blueprint $table) => $table->boolean('is_admin')->default(false));
        }

        Schema::create('user_checkins', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('destination_id')->constrained('destinations')->restrictOnDelete();
            $table->foreignUuid('trail_id')->nullable()->constrained('destination_trails')->nullOnDelete();
            $table->string('method');
            $table->string('verification_status');
            $table->timestamp('logged_at');
            $table->timestamp('verified_at')->nullable();
            $table->timestamp('uploaded_at')->nullable();
            $table->double('distance_m')->nullable();
            $table->integer('claim_radius_m')->nullable();
            $table->integer('awarded_points')->default(0);
            $table->uuid('idempotency_key');
            $table->string('rejection_code', 80)->nullable();
            $table->string('review_reason', 80)->nullable();
            $table->timestamp('reviewed_at')->nullable();
            $table->foreignUuid('reviewed_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->softDeletes();
            $table->unique(['user_id', 'idempotency_key']);
            $table->index(['user_id', 'logged_at'], 'user_checkins_user_history');
        });

        Schema::create('checkin_gps_evidence', function (Blueprint $table) {
            $table->foreignUuid('checkin_id')->primary()->constrained('user_checkins')->cascadeOnDelete();
            $table->double('latitude');
            $table->double('longitude');
            $table->decimal('accuracy_m', 8, 2);
            $table->timestamp('captured_at');
            $table->timestamp('device_at')->nullable();
            $table->timestamp('uploaded_at')->nullable();
            $table->boolean('is_mock')->default(false);
            $table->boolean('device_compromised')->default(false);
            $table->smallInteger('fix_count')->default(1);
            $table->integer('dwell_seconds')->default(0);
            $table->timestamp('expires_at');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('leaderboard_periods', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('kind');
            $table->timestamp('starts_at');
            $table->timestamp('ends_at');
            $table->timestamps();
            $table->unique(['kind', 'starts_at']);
        });

        Schema::create('point_events', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->restrictOnDelete();
            $table->foreignUuid('destination_id')->nullable()->constrained('destinations')->restrictOnDelete();
            $table->foreignUuid('checkin_id')->nullable()->constrained('user_checkins')->restrictOnDelete();
            $table->foreignUuid('period_id')->constrained('leaderboard_periods')->restrictOnDelete();
            $table->date('award_month')->nullable();
            $table->string('event_type');
            $table->integer('points');
            $table->uuid('reverses_event_id')->nullable();
            $table->string('reason')->nullable();
            $table->foreignUuid('created_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        DB::statement("CREATE UNIQUE INDEX IF NOT EXISTS point_events_checkin_award_unique ON point_events (checkin_id, period_id) WHERE event_type = 'award'");
        DB::statement("CREATE UNIQUE INDEX IF NOT EXISTS point_events_destination_month_award_unique ON point_events (user_id, destination_id, award_month) WHERE event_type = 'award'");
    }

    public function down(): void
    {
        Schema::dropIfExists('point_events');
        Schema::dropIfExists('leaderboard_periods');
        Schema::dropIfExists('checkin_gps_evidence');
        Schema::dropIfExists('user_checkins');
        if (Schema::hasColumn('users', 'is_admin')) {
            Schema::table('users', fn (Blueprint $table) => $table->dropColumn('is_admin'));
        }
    }
};
