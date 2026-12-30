<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('trip_rooms', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('host_user_id')->constrained('users')->restrictOnDelete();
            $table->foreignUuid('destination_id')->constrained('destinations')->restrictOnDelete();
            $table->string('title', 120);
            $table->timestampTz('target_at');
            $table->smallInteger('max_slots');
            $table->string('status')->default('open');
            $table->binary('invite_token_digest')->unique();
            $table->timestampTz('invite_expires_at');
            $table->timestampTz('completed_at')->nullable();
            $table->timestampTz('cancelled_at')->nullable();
            $table->timestampsTz();

            $table->index(['host_user_id', 'status', 'target_at']);
        });

        DB::statement("ALTER TABLE trip_rooms ADD CONSTRAINT trip_rooms_max_slots_check CHECK (max_slots BETWEEN 2 AND 100)");
        DB::statement("ALTER TABLE trip_rooms ADD CONSTRAINT trip_rooms_status_check CHECK (status IN ('open', 'locked', 'completed', 'cancelled'))");
        DB::statement("ALTER TABLE trip_rooms ADD CONSTRAINT trip_rooms_invite_expiry_check CHECK (invite_expires_at > created_at)");
        DB::statement("ALTER TABLE trip_rooms ADD CONSTRAINT trip_rooms_completed_check CHECK ((status = 'completed') = (completed_at IS NOT NULL))");
        DB::statement("ALTER TABLE trip_rooms ADD CONSTRAINT trip_rooms_cancelled_check CHECK ((status = 'cancelled') = (cancelled_at IS NOT NULL))");

        Schema::create('trip_room_members', function (Blueprint $table) {
            $table->foreignUuid('room_id')->constrained('trip_rooms')->cascadeOnDelete();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('role')->default('member');
            $table->string('status')->default('joined');
            $table->timestampTz('joined_at')->useCurrent();
            $table->timestampTz('left_at')->nullable();

            $table->primary(['room_id', 'user_id']);
        });

        DB::statement("ALTER TABLE trip_room_members ADD CONSTRAINT trip_room_members_role_check CHECK (role IN ('host', 'member'))");
        DB::statement("ALTER TABLE trip_room_members ADD CONSTRAINT trip_room_members_status_check CHECK (status IN ('joined', 'left', 'removed'))");

        DB::statement("CREATE UNIQUE INDEX trip_room_single_host ON trip_room_members (room_id) WHERE role = 'host' AND status = 'joined'");

        Schema::create('trip_room_addons', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('room_id')->constrained('trip_rooms')->cascadeOnDelete();
            $table->string('name', 80);
            $table->unsignedInteger('capacity')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampTz('created_at')->useCurrent();

            $table->unique(['room_id', 'name']);
            $table->unique(['id', 'room_id']);
        });

        DB::statement("ALTER TABLE trip_room_addons ADD CONSTRAINT trip_room_addons_capacity_check CHECK (capacity IS NULL OR capacity > 0)");

        Schema::create('trip_room_member_addons', function (Blueprint $table) {
            $table->uuid('addon_id');
            $table->foreignUuid('room_id');
            $table->foreignUuid('user_id');
            $table->timestampTz('selected_at')->useCurrent();

            $table->primary(['addon_id', 'user_id']);
            $table->foreign(['addon_id', 'room_id'])->references(['id', 'room_id'])->on('trip_room_addons')->cascadeOnDelete();
            $table->foreign(['room_id', 'user_id'])->references(['room_id', 'user_id'])->on('trip_room_members')->cascadeOnDelete();
        });

        Schema::create('trip_room_reports', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('room_id')->constrained('trip_rooms')->cascadeOnDelete();
            $table->foreignUuid('reporter_user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUuid('reported_user_id')->constrained('users')->cascadeOnDelete();
            $table->text('reason');
            $table->string('status')->default('pending');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('reviewed_at')->nullable();
            $table->foreignUuid('reviewed_by_user_id')->nullable()->constrained('users')->nullOnDelete();

        });

        DB::statement("ALTER TABLE trip_room_reports ADD CONSTRAINT trip_room_reports_status_check CHECK (status IN ('pending', 'reviewed', 'dismissed'))");
        DB::statement("ALTER TABLE trip_room_reports ADD CONSTRAINT trip_room_reports_reporter_check CHECK (reporter_user_id <> reported_user_id)");

        DB::statement("CREATE INDEX trip_room_reports_queue ON trip_room_reports (status, created_at) WHERE status = 'pending'");

        Schema::create('trip_room_attendance', function (Blueprint $table) {
            $table->foreignUuid('room_id');
            $table->foreignUuid('user_id');
            $table->string('status');
            $table->timestampTz('confirmed_at')->nullable();
            $table->foreignUuid('checkin_id')->nullable()->unique()->constrained('user_checkins')->nullOnDelete();

            $table->primary(['room_id', 'user_id']);
            $table->foreign(['room_id', 'user_id'])->references(['room_id', 'user_id'])->on('trip_room_members')->cascadeOnDelete();
        });

        DB::statement("ALTER TABLE trip_room_attendance ADD CONSTRAINT trip_room_attendance_status_check CHECK (status IN ('pending', 'attended', 'absent'))");
    }

    public function down(): void
    {
        Schema::dropIfExists('trip_room_attendance');
        Schema::dropIfExists('trip_room_reports');
        Schema::dropIfExists('trip_room_member_addons');
        Schema::dropIfExists('trip_room_addons');
        Schema::dropIfExists('trip_room_members');
        Schema::dropIfExists('trip_rooms');
    }
};
