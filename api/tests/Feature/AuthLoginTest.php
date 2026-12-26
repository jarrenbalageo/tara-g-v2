<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthLoginTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_returns_token(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'password',
        ])->assertOk()->assertJsonPath('data.user.email', 'ada@example.com');
    }

    public function test_wrong_password_is_generic(): void
    {
        User::factory()->create(['email' => 'ada@example.com']);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'wrong-password',
        ])->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated')
            ->assertJsonPath('message', 'Email or password is incorrect.');
    }

    public function test_unknown_email_is_the_same_generic_error(): void
    {
        $this->postJson('/api/v1/auth/login', [
            'email' => 'missing@example.com',
            'password' => 'password',
        ])->assertUnauthorized()
            ->assertJsonPath('message', 'Email or password is incorrect.');
    }

    public function test_unverified_user_can_login_and_call_me(): void
    {
        $user = User::factory()->unverified()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);

        $token = $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'password',
        ])->json('data.token');

        $this->withToken($token)->getJson('/api/v1/me')
            ->assertOk()
            ->assertJsonPath('data.email_verified_at', null);
    }

    public function test_login_is_rate_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/login', [
                'email' => 'ada@example.com',
                'password' => 'wrong-password',
            ]);
        }

        $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'wrong-password',
        ])->assertStatus(429)->assertJsonPath('code', 'rate_limited');
    }

    public function test_login_matches_email_case_insensitively(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'Ada@Example.com',
            'password' => 'password',
        ])->assertOk()->assertJsonPath('data.user.email', 'ada@example.com');
    }

    public function test_deleted_or_suspended_user_gets_the_same_generic_error(): void
    {
        $deleted = User::factory()->create(['email' => 'deleted@example.com']);
        $deleted->forceFill(['deleted_at' => now()])->save();

        $suspended = User::factory()->create([
            'email' => 'suspended@example.com',
            'status' => 'suspended',
        ]);

        $statusDeleted = User::factory()->create([
            'email' => 'gone@example.com',
            'status' => 'deleted',
        ]);

        foreach (['deleted@example.com', 'suspended@example.com', 'gone@example.com'] as $email) {
            $this->postJson('/api/v1/auth/login', [
                'email' => $email,
                'password' => 'password',
            ])->assertUnauthorized()
                ->assertJsonPath('code', 'unauthenticated')
                ->assertJsonPath('message', 'Email or password is incorrect.');
        }

        $this->assertNotNull($deleted->fresh()->deleted_at);
        $this->assertSame('suspended', $suspended->fresh()->status);
        $this->assertSame('deleted', $statusDeleted->fresh()->status);
    }

    public function test_login_requires_email_and_password(): void
    {
        $this->postJson('/api/v1/auth/login', [])
            ->assertStatus(422)
            ->assertJsonPath('code', 'validation');
    }

    public function test_register_is_rate_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/register', [
                'email' => "user{$i}@example.com",
            ]);
        }

        $this->postJson('/api/v1/auth/register', [
            'email' => 'user5@example.com',
        ])->assertStatus(429)->assertJsonPath('code', 'rate_limited');
    }
}
