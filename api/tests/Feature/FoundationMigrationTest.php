<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class FoundationMigrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_foundation_tables_exist_with_nullable_credentials(): void
    {
        $this->assertTrue(Schema::hasTable('users'));
        $this->assertTrue(Schema::hasTable('user_profiles'));
        $this->assertTrue(Schema::hasTable('user_blocks'));
        $this->assertTrue(Schema::hasColumn('users', 'email'));
        $this->assertTrue(Schema::hasColumn('users', 'password_hash'));
        $this->assertTrue(Schema::hasColumn('users', 'location_evidence_consent_at'));
        $this->assertTrue(Schema::hasTable('personal_access_tokens'));
    }

    public function test_auth_and_onboarding_tables_exist(): void
    {
        $this->assertTrue(Schema::hasColumn('users', 'terms_accepted_at'));
        $this->assertTrue(Schema::hasColumn('users', 'terms_version'));
        $this->assertTrue(Schema::hasTable('user_onboarding_states'));
        $this->assertTrue(Schema::hasTable('user_category_preferences'));
        $this->assertTrue(Schema::hasTable('user_difficulty_preferences'));
    }

    public function test_password_reset_tokens_table_matches_laravel_broker(): void
    {
        $this->assertTrue(Schema::hasTable('password_reset_tokens'));
        $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'email'));
        $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'token'));
        $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'created_at'));
        $this->assertFalse(Schema::hasColumn('password_reset_tokens', 'user_id'));
        $this->assertFalse(Schema::hasColumn('password_reset_tokens', 'token_digest'));
    }

    public function test_destination_catalog_read_tables_exist(): void
    {
        $this->assertTrue(Schema::hasTable('destinations'));
        $this->assertTrue(Schema::hasTable('destination_aliases'));
        $this->assertTrue(Schema::hasTable('destination_trails'));
        $this->assertTrue(Schema::hasTable('destination_trail_status_events'));
        $this->assertTrue(Schema::hasColumn('destinations', 'curated_fields'));
        $this->assertTrue(Schema::hasColumn('destination_trails', 'is_main'));
        $this->assertTrue(Schema::hasColumn('destination_trails', 'fees_text'));
        $this->assertFalse(Schema::hasTable('destination_closure_reports'));
        $this->assertFalse(Schema::hasTable('destination_import_runs'));
    }
}
