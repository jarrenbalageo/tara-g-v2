<?php

namespace Tests\Feature;

use App\Actions\SyncOnboardingPreferences;
use App\Models\Profile;
use App\Models\User;
use Illuminate\Auth\Notifications\VerifyEmail;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class AuthRegisterTest extends TestCase
{
    use RefreshDatabase;

    private function payload(array $overrides = []): array
    {
        return array_merge([
            'display_name' => 'Ada',
            'email' => 'ada@example.com',
            'password' => 'password1',
            'password_confirmation' => 'password1',
            'location_evidence_consent' => true,
            'terms_accepted' => true,
            'terms_version' => '2026-12-26',
        ], $overrides);
    }

    public function test_register_creates_user_profile_consent_terms_and_token(): void
    {
        Notification::fake();

        $response = $this->postJson('/api/v1/auth/register', $this->payload());

        $response->assertCreated()
            ->assertJsonPath('data.user.email', 'ada@example.com')
            ->assertJsonPath('data.user.display_name', 'Ada')
            ->assertJsonMissingPath('data.user.password_hash');
        $this->assertNotEmpty($response->json('data.token'));

        $user = User::query()->where('email', 'ada@example.com')->first();
        $this->assertNotNull($user);
        $this->assertNotNull($user->location_evidence_consent_at);
        $this->assertNotNull($user->terms_accepted_at);
        $this->assertSame('2026-12-26', $user->terms_version);
        $this->assertSame('Ada', $user->profile->display_name);
        Notification::assertSentTo($user, VerifyEmail::class);
    }

    public function test_register_sends_verification_mail_and_returns_token(): void
    {
        $response = $this->postJson('/api/v1/auth/register', $this->payload());

        $response->assertCreated()
            ->assertJsonPath('data.user.email', 'ada@example.com');
        $this->assertNotEmpty($response->json('data.token'));

        $messages = Mail::mailer()->getSymfonyTransport()->messages();
        $this->assertCount(1, $messages);
        $this->assertSame('ada@example.com', $messages->first()->getOriginalMessage()->getTo()[0]->getAddress());
    }

    public function test_register_without_consent_creates_nothing(): void
    {
        $this->postJson('/api/v1/auth/register', $this->payload([
            'location_evidence_consent' => false,
        ]))->assertStatus(422)->assertJsonPath('code', 'validation');

        $this->assertSame(0, User::query()->count());
    }

    public function test_register_without_terms_creates_nothing(): void
    {
        $this->postJson('/api/v1/auth/register', $this->payload([
            'terms_accepted' => false,
        ]))->assertStatus(422);

        $this->assertSame(0, User::query()->count());
    }

    public function test_duplicate_email_does_not_reveal_account(): void
    {
        Notification::fake();
        $this->postJson('/api/v1/auth/register', $this->payload())->assertCreated();

        $this->postJson('/api/v1/auth/register', $this->payload())
            ->assertStatus(422)
            ->assertJsonPath('code', 'validation')
            ->assertJsonPath('message', 'Could not create the account.')
            ->assertJsonMissing(['email' => 'ada@example.com']);
    }

    public function test_register_with_onboarding_writes_preferences(): void
    {
        Notification::fake();

        $this->postJson('/api/v1/auth/register', $this->payload([
            'onboarding' => [
                'categories' => ['peak'],
                'difficulties' => ['major'],
                'home_region' => 'CAR',
            ],
        ]))->assertCreated();

        $user = User::query()->where('email', 'ada@example.com')->first();
        $this->assertNotNull($user->onboardingState->completed_at);
        $this->assertSame('CAR', $user->profile->home_region);
        $this->assertDatabaseHas('user_category_preferences', [
            'user_id' => $user->id,
            'category' => 'peak',
        ]);
    }

    public function test_register_rolls_back_when_onboarding_write_fails(): void
    {
        Notification::fake();
        $this->app->instance(SyncOnboardingPreferences::class, new class extends SyncOnboardingPreferences
        {
            public function handle(User $user, array $payload): void
            {
                throw new \RuntimeException('onboarding failed');
            }
        });

        $this->postJson('/api/v1/auth/register', $this->payload([
            'onboarding' => ['categories' => ['peak'], 'difficulties' => []],
        ]))->assertStatus(500);

        $this->assertSame(0, User::query()->count());
        $this->assertSame(0, Profile::query()->count());
    }
}
