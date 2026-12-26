<?php

namespace Tests\Feature;

use Tests\TestCase;

class RequestIdAndErrorShapeTest extends TestCase
{
    public function test_health_echoes_request_id(): void
    {
        $response = $this->getJson('/api/v1/health', ['X-Request-Id' => 'req-123']);
        $response->assertHeader('X-Request-Id', 'req-123');
    }

    public function test_missing_route_uses_json_error_contract(): void
    {
        $response = $this->getJson('/api/v1/does-not-exist');
        $response->assertNotFound()
            ->assertJsonStructure(['code', 'message', 'request_id']);
    }
}
