<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('destination_submissions', function (Blueprint $table) {
            $table->uuid('idempotency_key')->nullable();
            $table->unique(['submitted_by_user_id', 'idempotency_key'], 'destination_submissions_idempotency');
        });
    }

    public function down(): void
    {
        Schema::table('destination_submissions', function (Blueprint $table) {
            $table->dropUnique('destination_submissions_idempotency');
            $table->dropColumn('idempotency_key');
        });
    }
};
