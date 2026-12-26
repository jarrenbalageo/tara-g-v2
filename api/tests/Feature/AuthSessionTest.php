<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthSessionTest extends TestCase
{
    use RefreshDatabase;

    public function test_me_requires_token(): void
    {
        $this->getJson('/api/v1/me')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated')
            ->assertJsonPath('message', 'Unauthenticated');
    }

    public function test_me_returns_the_authenticated_user(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->getJson('/api/v1/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'ada@example.com')
            ->assertJsonPath('data.display_name', 'Ada')
            ->assertJsonMissingPath('data.password_hash');
    }

    public function test_logout_revokes_current_token(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->postJson('/api/v1/auth/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/me')->assertUnauthorized();
    }

    public function test_me_rejects_deleted_or_suspended_token_holders(): void
    {
        $deleted = User::factory()->create(['email' => 'deleted@example.com']);
        $deleted->profile()->create(['user_id' => $deleted->id, 'display_name' => 'Deleted']);
        $deletedToken = $deleted->createToken('mobile')->plainTextToken;
        $deleted->forceFill(['deleted_at' => now()])->save();

        $suspended = User::factory()->create(['email' => 'suspended@example.com']);
        $suspended->profile()->create(['user_id' => $suspended->id, 'display_name' => 'Suspended']);
        $suspendedToken = $suspended->createToken('mobile')->plainTextToken;
        $suspended->forceFill(['status' => 'suspended'])->save();

        $statusDeleted = User::factory()->create(['email' => 'gone@example.com']);
        $statusDeleted->profile()->create(['user_id' => $statusDeleted->id, 'display_name' => 'Gone']);
        $statusDeletedToken = $statusDeleted->createToken('mobile')->plainTextToken;
        $statusDeleted->forceFill(['status' => 'deleted'])->save();

        foreach ([$deletedToken, $suspendedToken, $statusDeletedToken] as $token) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson('/api/v1/me')
                ->assertUnauthorized()
                ->assertJsonPath('code', 'unauthenticated')
                ->assertJsonPath('message', 'Unauthenticated');
        }
    }
}
