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
}
