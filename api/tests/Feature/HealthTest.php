<?php

namespace Tests\Feature;

use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_health_reports_app_database_and_queue(): void
    {
        $response = $this->getJson('/api/v1/health');
        $response->assertOk()
            ->assertJsonPath('data.app', 'ok')
            ->assertJsonPath('data.database', 'ok')
            ->assertJsonPath('data.queue', 'ok');
    }
}
