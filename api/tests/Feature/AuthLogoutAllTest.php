<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthLogoutAllTest extends TestCase
{
    use RefreshDatabase;

    public function test_logout_all_requires_token(): void
    {
        $this->postJson('/api/v1/auth/logout-all')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated');
    }

    public function test_logout_all_revokes_every_token(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $first = $user->createToken('mobile')->plainTextToken;
        $second = $user->createToken('mobile')->plainTextToken;

        $this->withToken($first)->postJson('/api/v1/auth/logout-all')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($first)->getJson('/api/v1/me')->assertUnauthorized();
        $this->app['auth']->forgetGuards();
        $this->withToken($second)->getJson('/api/v1/me')->assertUnauthorized();
    }
}
