<?php

namespace Tests\Feature;

use App\Actions\SyncOnboardingPreferences;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class OnboardingSyncTest extends TestCase
{
    use RefreshDatabase;

    public function test_put_onboarding_replaces_preferences_idempotently(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $body = [
            'categories' => ['peak', 'trail'],
            'difficulties' => [],
            'home_region' => null,
        ];

        $this->withToken($token)->putJson('/api/v1/me/onboarding', $body)->assertOk();
        $this->withToken($token)->putJson('/api/v1/me/onboarding', $body)->assertOk();

        $this->assertSame(2, DB::table('user_category_preferences')->where('user_id', $user->id)->count());
        $this->assertNotNull($user->fresh()->onboardingState->completed_at);
    }

    public function test_put_onboarding_requires_auth(): void
    {
        $this->putJson('/api/v1/me/onboarding', [
            'categories' => [],
            'difficulties' => [],
        ])->assertUnauthorized();
    }

    public function test_put_onboarding_returns_me_resource_and_writes_home_region(): void
    {
        $user = User::factory()->create(['email' => 'ada@example.com']);
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->putJson('/api/v1/me/onboarding', [
            'categories' => ['peak'],
            'difficulties' => ['major'],
            'home_region' => 'CAR',
        ])
            ->assertOk()
            ->assertJsonPath('data.email', 'ada@example.com')
            ->assertJsonPath('data.display_name', 'Ada')
            ->assertJsonPath('data.home_region', 'CAR')
            ->assertJsonMissingPath('data.password_hash');

        $this->assertSame('CAR', $user->fresh()->profile->home_region);
        $this->assertDatabaseHas('user_difficulty_preferences', [
            'user_id' => $user->id,
            'difficulty' => 'major',
        ]);
    }

    public function test_put_onboarding_replaces_previous_preferences(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->putJson('/api/v1/me/onboarding', [
            'categories' => ['peak', 'trail'],
            'difficulties' => ['minor'],
            'home_region' => 'NCR',
        ])->assertOk();

        $this->withToken($token)->putJson('/api/v1/me/onboarding', [
            'categories' => ['camp'],
            'difficulties' => [],
        ])->assertOk();

        $this->assertSame(1, DB::table('user_category_preferences')->where('user_id', $user->id)->count());
        $this->assertDatabaseHas('user_category_preferences', [
            'user_id' => $user->id,
            'category' => 'camp',
        ]);
        $this->assertSame(0, DB::table('user_difficulty_preferences')->where('user_id', $user->id)->count());
        $this->assertNull($user->fresh()->profile->home_region);
    }

    public function test_put_onboarding_rejects_invalid_values(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->putJson('/api/v1/me/onboarding', [
            'categories' => ['not-a-category'],
            'difficulties' => [],
        ])
            ->assertStatus(422)
            ->assertJsonPath('code', 'validation');

        $this->assertSame(0, DB::table('user_category_preferences')->where('user_id', $user->id)->count());
        $this->assertNull($user->fresh()->onboardingState);
    }

    public function test_put_onboarding_rejects_deleted_or_suspended_token_holders(): void
    {
        $deleted = User::factory()->create(['email' => 'deleted@example.com']);
        $deleted->profile()->create(['user_id' => $deleted->id, 'display_name' => 'Deleted']);
        $deletedToken = $deleted->createToken('mobile')->plainTextToken;
        $deleted->forceFill(['deleted_at' => now()])->save();

        $suspended = User::factory()->create(['email' => 'suspended@example.com']);
        $suspended->profile()->create(['user_id' => $suspended->id, 'display_name' => 'Suspended']);
        $suspendedToken = $suspended->createToken('mobile')->plainTextToken;
        $suspended->forceFill(['status' => 'suspended'])->save();

        foreach ([$deletedToken, $suspendedToken] as $token) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->putJson('/api/v1/me/onboarding', [
                'categories' => ['peak'],
                'difficulties' => [],
            ])
                ->assertUnauthorized()
                ->assertJsonPath('code', 'unauthenticated')
                ->assertJsonPath('message', 'Unauthenticated');
        }

        $this->assertSame(0, DB::table('user_category_preferences')->count());
    }

    public function test_put_onboarding_rolls_back_when_sync_fails(): void
    {
        $user = User::factory()->create();
        $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada', 'home_region' => 'NCR']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->app->instance(SyncOnboardingPreferences::class, new class extends SyncOnboardingPreferences
        {
            public function handle(User $user, array $payload): void
            {
                parent::handle($user, $payload);
                throw new \RuntimeException('onboarding failed');
            }
        });

        $this->withToken($token)->putJson('/api/v1/me/onboarding', [
            'categories' => ['peak'],
            'difficulties' => ['major'],
            'home_region' => 'CAR',
        ])->assertStatus(500);

        $this->assertSame(0, DB::table('user_category_preferences')->where('user_id', $user->id)->count());
        $this->assertSame('NCR', $user->fresh()->profile->home_region);
        $this->assertNull($user->fresh()->onboardingState);
    }
}
