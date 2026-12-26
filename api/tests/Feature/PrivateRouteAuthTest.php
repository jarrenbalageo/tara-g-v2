<?php

namespace Tests\Feature;

use Tests\TestCase;

class PrivateRouteAuthTest extends TestCase
{
    public function test_private_route_rejects_missing_token(): void
    {
        $this->getJson('/api/v1/private-check')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated');
    }

    public function test_private_route_rejects_missing_token_without_json_accept_header(): void
    {
        $this->get('/api/v1/private-check')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated');
    }
}
