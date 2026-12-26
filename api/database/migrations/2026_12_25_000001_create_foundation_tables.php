<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // 00-foundation.sql already wraps DDL in BEGIN/COMMIT.
    public $withinTransaction = false;

    public function up(): void
    {
        DB::unprepared(file_get_contents(dirname(base_path()).'/database/schema/00-foundation.sql'));
    }

    public function down(): void
    {
        Schema::dropIfExists('user_blocks');
        Schema::dropIfExists('user_profiles');
        Schema::dropIfExists('users');
    }
};
