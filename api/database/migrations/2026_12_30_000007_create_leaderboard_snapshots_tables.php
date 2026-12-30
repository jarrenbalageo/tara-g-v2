<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('leaderboard_snapshots', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('period_id')->constrained('leaderboard_periods')->cascadeOnDelete();
            $table->string('scope', 16);
            $table->string('scope_key', 64)->default('*');
            $table->string('status', 16);
            $table->timestampTz('generated_at')->nullable();
            $table->timestampTz('created_at')->useCurrent();

            $table->unique(['period_id', 'scope', 'scope_key']);
        });

        Schema::create('leaderboard_entries', function (Blueprint $table) {
            $table->foreignUuid('snapshot_id')->constrained('leaderboard_snapshots')->cascadeOnDelete();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->unsignedInteger('rank');
            $table->integer('points');
            $table->unsignedInteger('verified_count');
            $table->timestampTz('last_point_at')->nullable();

            $table->primary(['snapshot_id', 'user_id']);
            $table->unique(['snapshot_id', 'rank']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('leaderboard_entries');
        Schema::dropIfExists('leaderboard_snapshots');
    }
};
