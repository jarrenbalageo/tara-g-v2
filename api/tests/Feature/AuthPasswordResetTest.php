<?php

namespace Tests\Feature;

use App\Models\User;
use App\Notifications\ResetPasswordNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class AuthPasswordResetTest extends TestCase
{
    use RefreshDatabase;

    public function test_forgot_password_is_generic_for_unknown_and_known_emails(): void
    {
        Notification::fake();
        User::factory()->create(['email' => 'ada@example.com']);

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'missing@example.com'])
            ->assertOk()
            ->assertJsonPath('data.ok', true);
        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])
            ->assertOk()
            ->assertJsonPath('data.ok', true);
    }

    public function test_forgot_password_stores_hash_and_notifies_eligible_user(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'ada@example.com']);

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'Ada@Example.com'])
            ->assertOk();

        $this->assertTrue(DB::table('password_reset_tokens')->where('email', 'ada@example.com')->exists());
        Notification::assertSentTo($user, ResetPasswordNotification::class);
    }

    public function test_forgot_password_skips_ineligible_users(): void
    {
        Notification::fake();

        $suspended = User::factory()->create(['email' => 'suspended@example.com', 'status' => 'suspended']);
        $deleted = User::factory()->create(['email' => 'deleted@example.com']);
        $deleted->forceFill(['deleted_at' => now()])->save();
        $passwordless = User::factory()->create(['email' => 'social@example.com', 'password_hash' => null]);

        foreach (['suspended@example.com', 'deleted@example.com', 'social@example.com'] as $email) {
            $this->postJson('/api/v1/auth/forgot-password', ['email' => $email])
                ->assertOk()
                ->assertJsonPath('data.ok', true);
        }

        Notification::assertNothingSent();
        $this->assertSame(0, DB::table('password_reset_tokens')->count());
        $this->assertSame('suspended', $suspended->fresh()->status);
        $this->assertNull($passwordless->fresh()->password_hash);
    }

    public function test_forgot_password_mail_failure_still_returns_success(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);

        $this->partialMock(\Illuminate\Contracts\Notifications\Dispatcher::class, function ($mock) {
            $mock->shouldReceive('send')->andThrow(new \RuntimeException('mail down'));
        });

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])
            ->assertOk()
            ->assertJsonPath('data.ok', true);
    }

    public function test_forgot_password_is_rate_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com']);
        }

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])
            ->assertStatus(429)
            ->assertJsonPath('code', 'rate_limited');
    }

    public function test_forgot_password_broker_throttle_does_not_resend(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'ada@example.com']);

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])
            ->assertOk()
            ->assertJsonPath('data.ok', true);

        $first = DB::table('password_reset_tokens')->where('email', 'ada@example.com')->first();
        $this->assertNotNull($first);

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])
            ->assertOk()
            ->assertJsonPath('data.ok', true);

        $second = DB::table('password_reset_tokens')->where('email', 'ada@example.com')->first();
        $this->assertSame($first->token, $second->token);
        Notification::assertSentToTimes($user, ResetPasswordNotification::class, 1);
    }

    public function test_reset_password_updates_hash_and_revokes_tokens(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $oldToken = $user->createToken('mobile')->plainTextToken;
        $plain = null;

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])->assertOk();
        Notification::assertSentTo($user, ResetPasswordNotification::class, function ($notification) use (&$plain) {
            $plain = $notification->token;
            return true;
        });

        $this->postJson('/api/v1/auth/reset-password', [
            'email' => 'ada@example.com',
            'token' => $plain,
            'password' => 'new-password',
            'password_confirmation' => 'new-password',
        ])->assertOk()->assertJsonPath('data.ok', true)
            ->assertJsonMissingPath('data.token');

        $this->assertFalse(DB::table('password_reset_tokens')->where('email', 'ada@example.com')->exists());
        $this->withToken($oldToken)->getJson('/api/v1/me')->assertUnauthorized();
        $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'new-password',
        ])->assertOk();
    }

    public function test_invalid_reset_token_is_generic_and_changes_nothing(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $hash = $user->password_hash;

        $this->postJson('/api/v1/auth/reset-password', [
            'email' => 'ada@example.com',
            'token' => 'bad-token',
            'password' => 'new-password',
            'password_confirmation' => 'new-password',
        ])->assertStatus(422)
            ->assertJsonPath('message', 'Could not reset the password.');

        $this->assertSame($hash, $user->fresh()->password_hash);
    }

    public function test_expired_reset_token_is_generic_and_changes_nothing(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $hash = $user->password_hash;
        $plain = null;

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])->assertOk();
        Notification::assertSentTo($user, ResetPasswordNotification::class, function ($notification) use (&$plain) {
            $plain = $notification->token;
            return true;
        });

        DB::table('password_reset_tokens')->where('email', 'ada@example.com')->update([
            'created_at' => now()->subMinutes(61),
        ]);

        $this->postJson('/api/v1/auth/reset-password', [
            'email' => 'ada@example.com',
            'token' => $plain,
            'password' => 'new-password',
            'password_confirmation' => 'new-password',
        ])->assertStatus(422)
            ->assertJsonPath('message', 'Could not reset the password.');

        $this->assertSame($hash, $user->fresh()->password_hash);
    }

    public function test_reset_password_is_rate_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/reset-password', [
                'email' => 'ada@example.com',
                'token' => 'bad-token',
                'password' => 'new-password',
                'password_confirmation' => 'new-password',
            ]);
        }

        $this->postJson('/api/v1/auth/reset-password', [
            'email' => 'ada@example.com',
            'token' => 'bad-token',
            'password' => 'new-password',
            'password_confirmation' => 'new-password',
        ])->assertStatus(429)->assertJsonPath('code', 'rate_limited');
    }

    public function test_reset_password_updates_live_user_when_deleted_email_is_reused(): void
    {
        Notification::fake();

        $deleted = User::factory()->create(['email' => 'ada@example.com']);
        $deletedHash = $deleted->password_hash;
        $deleted->forceFill(['deleted_at' => now()])->save();

        $live = User::factory()->create(['email' => 'ada@example.com']);
        $live->profile()->create(['user_id' => $live->id, 'display_name' => 'Ada']);
        $liveHash = $live->password_hash;
        $plain = null;

        $this->postJson('/api/v1/auth/forgot-password', ['email' => 'ada@example.com'])->assertOk();
        Notification::assertSentTo($live, ResetPasswordNotification::class, function ($notification) use (&$plain) {
            $plain = $notification->token;
            return true;
        });

        $this->postJson('/api/v1/auth/reset-password', [
            'email' => 'ada@example.com',
            'token' => $plain,
            'password' => 'new-password',
            'password_confirmation' => 'new-password',
        ])->assertOk()->assertJsonPath('data.ok', true);

        $this->assertNotSame($liveHash, $live->fresh()->password_hash);
        $this->assertSame($deletedHash, $deleted->fresh()->password_hash);
        $this->postJson('/api/v1/auth/login', [
            'email' => 'ada@example.com',
            'password' => 'new-password',
        ])->assertOk();
    }
}
