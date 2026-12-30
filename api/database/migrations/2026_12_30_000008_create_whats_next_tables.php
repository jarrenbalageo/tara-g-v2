<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('saved_destinations', function (Blueprint $table) {
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUuid('destination_id')->constrained('destinations')->cascadeOnDelete();
            $table->timestampTz('saved_at')->useCurrent();

            $table->primary(['user_id', 'destination_id']);
        });

        Schema::create('destination_recommendations', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUuid('destination_id')->constrained('destinations')->cascadeOnDelete();
            $table->char('filter_fingerprint', 64);
            $table->timestampTz('recommended_at')->useCurrent();

            $table->index(['user_id', 'recommended_at', 'id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('destination_recommendations');
        Schema::dropIfExists('saved_destinations');
    }
};
