<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('CREATE TABLE IF NOT EXISTS password_reset_tokens (
            email varchar(255) PRIMARY KEY,
            token varchar(255) NOT NULL,
            created_at timestamptz
        )');
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS password_reset_tokens');
    }
};
