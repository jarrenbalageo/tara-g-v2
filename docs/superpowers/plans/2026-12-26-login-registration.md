# Login and Registration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace placeholder Register / Sign in with email and password forms, consent, onboarding sync, session restore, and logout.

**Architecture:** Laravel Sanctum personal access tokens under `/api/v1`. Flutter `features/auth/` owns Auth Bloc, repository, and plain forms. Tokens stay in `SecureTokenStore`. Onboarding draft syncs once after register or first sign-in, then the local draft is deleted. Auth screens stay plain: no climb scene, no game layer.

**Tech Stack:** Laravel 13, Sanctum 4, PostgreSQL, Flutter 3.50.3, flutter_bloc, GetIt, Drift, existing `ApiClient`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-26-login-registration-design.md`
- Scope: email/password register and sign-in, consent, onboarding sync, session restore, logout
- No Google, Apple, password reset, logout-all, account deletion, phone OTP, or account linking
- Consent declined creates no account
- Send a verification email. Do not block sign-in or `/me` on unverified email
- Privacy notice is an in-app page. No public URL
- Terms version is exactly `2026-12-26`. Store `terms_accepted_at` and `terms_version`
- Auth screens use `bg`, `surface`, `text`, `primary`, `border`. No climb scene
- After auth, open placeholder home with Sign out
- Tokens never go in Drift
- Login, registration, and `/me` stay online-only. Never queue credential writes
- Every HTTP call uses try/catch
- Launch copy is plain English from `mobile/lib/l10n/app_en.arb`
- JSON errors stay `{ "code", "message", "request_id" }`. Validation may also include `errors`
- Duplicate email and wrong password never reveal whether an email exists
- Rate-limit register and login: 5 attempts per minute per IP
- Never log passwords, tokens, or full request bodies
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Categories: `peak`, `trail`, `camp`, `viewpoint`, `waterfall`, `landmark`
- Difficulties: `minor`, `major`, `technical`
- Home regions: `NCR`, `CAR`, `Region I`, `Region II`, `Region III`, `Region IV-A`, `MIMAROPA`, `Region V`, `Region VI`, `NIR`, `Region VII`, `Region VIII`, `Region IX`, `Region X`, `Region XI`, `Region XII`, `Region XIII`, `BARMM`

## File map

Create:

- `api/database/migrations/2026_12_26_000003_create_auth_and_onboarding_tables.php`
- `api/app/Models/UserOnboardingState.php`
- `api/app/Http/Controllers/Api/V1/AuthController.php`
- `api/app/Http/Controllers/Api/V1/MeController.php`
- `api/app/Http/Requests/RegisterRequest.php`
- `api/app/Http/Requests/LoginRequest.php`
- `api/app/Http/Requests/SyncOnboardingRequest.php`
- `api/app/Actions/SyncOnboardingPreferences.php`
- `api/app/Http/Resources/MeResource.php`
- `api/tests/Feature/AuthRegisterTest.php`
- `api/tests/Feature/AuthLoginTest.php`
- `api/tests/Feature/AuthSessionTest.php`
- `api/tests/Feature/OnboardingSyncTest.php`
- `mobile/lib/features/auth/domain/entities/auth_session.dart`
- `mobile/lib/features/auth/domain/repositories/auth_repository.dart`
- `mobile/lib/features/auth/domain/usecases/restore_session.dart`
- `mobile/lib/features/auth/domain/usecases/register_account.dart`
- `mobile/lib/features/auth/domain/usecases/sign_in.dart`
- `mobile/lib/features/auth/domain/usecases/sign_out.dart`
- `mobile/lib/features/auth/domain/usecases/sync_onboarding_draft.dart`
- `mobile/lib/features/auth/data/datasources/auth_remote_data_source.dart`
- `mobile/lib/features/auth/data/repositories/auth_repository_impl.dart`
- `mobile/lib/features/auth/presentation/bloc/auth_bloc.dart`
- `mobile/lib/features/auth/presentation/bloc/auth_event.dart`
- `mobile/lib/features/auth/presentation/bloc/auth_state.dart`
- `mobile/lib/features/auth/presentation/pages/auth_gate_page.dart`
- `mobile/lib/features/auth/presentation/pages/register_page.dart`
- `mobile/lib/features/auth/presentation/pages/consent_page.dart`
- `mobile/lib/features/auth/presentation/pages/sign_in_page.dart`
- `mobile/lib/features/auth/presentation/pages/privacy_notice_page.dart`
- `mobile/lib/features/auth/presentation/pages/placeholder_home_page.dart`
- `mobile/test/features/auth/auth_bloc_test.dart`
- `mobile/test/features/auth/auth_pages_test.dart`

Modify:

- `api/app/Models/User.php`
- `api/app/Models/Profile.php`
- `api/database/factories/UserFactory.php`
- `api/routes/api.php`
- `api/bootstrap/app.php`
- `api/app/Providers/AppServiceProvider.php`
- `api/tests/Feature/FoundationMigrationTest.php`
- `mobile/lib/core/error/failure.dart`
- `mobile/lib/core/network/api_client.dart`
- `mobile/lib/features/onboarding/domain/repositories/onboarding_repository.dart`
- `mobile/lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`
- `mobile/lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`
- `mobile/lib/core/di/injection.dart`
- `mobile/lib/core/router/app_router.dart`
- `mobile/lib/main.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/test/core/injection_test.dart`
- `mobile/test/features/onboarding/onboarding_page_test.dart`
- `mobile/test/widget_test.dart`
- `mobile/test/l10n/app_localizations_test.dart`

Delete after auth pages exist:

- `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`

---

### Task 1: Auth and onboarding schema

**Files:**
- Create: `api/database/migrations/2026_12_26_000003_create_auth_and_onboarding_tables.php`
- Modify: `api/tests/Feature/FoundationMigrationTest.php`
- Modify: `api/app/Models/User.php`
- Modify: `api/app/Models/Profile.php`
- Create: `api/app/Models/UserOnboardingState.php`
- Modify: `api/database/factories/UserFactory.php`

**Interfaces:**
- Consumes: existing `users`, `user_profiles`, Sanctum tokens
- Produces: `users.terms_accepted_at`, `users.terms_version`, tables `user_onboarding_states`, `user_category_preferences`, `user_difficulty_preferences`; `User::profile()`, `User::onboardingState()`

- [ ] **Step 1: Write the failing test**

Add to `FoundationMigrationTest`:

```php
public function test_auth_and_onboarding_tables_exist(): void
{
    $this->assertTrue(Schema::hasColumn('users', 'terms_accepted_at'));
    $this->assertTrue(Schema::hasColumn('users', 'terms_version'));
    $this->assertTrue(Schema::hasTable('user_onboarding_states'));
    $this->assertTrue(Schema::hasTable('user_category_preferences'));
    $this->assertTrue(Schema::hasTable('user_difficulty_preferences'));
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=test_auth_and_onboarding_tables_exist
```

Expected: FAIL, columns/tables missing

- [ ] **Step 3: Write the migration and models**

`api/database/migrations/2026_12_26_000003_create_auth_and_onboarding_tables.php`:

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->timestampTz('terms_accepted_at')->nullable();
            $table->string('terms_version', 32)->nullable();
        });

        DB::unprepared(file_get_contents(dirname(base_path()).'/database/schema/00-01-onboarding.sql'));
    }

    public function down(): void
    {
        Schema::dropIfExists('user_difficulty_preferences');
        Schema::dropIfExists('user_category_preferences');
        Schema::dropIfExists('user_onboarding_states');
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['terms_accepted_at', 'terms_version']);
        });
    }
};
```

Update `User`:

```php
use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Relations\HasOne;

class User extends Authenticatable implements MustVerifyEmail
{
    protected $fillable = [
        'email',
        'password_hash',
        'status',
        'email_verified_at',
        'location_evidence_consent_at',
        'terms_accepted_at',
        'terms_version',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'location_evidence_consent_at' => 'datetime',
            'terms_accepted_at' => 'datetime',
        ];
    }

    public function profile(): HasOne
    {
        return $this->hasOne(Profile::class, 'user_id');
    }

    public function onboardingState(): HasOne
    {
        return $this->hasOne(UserOnboardingState::class, 'user_id');
    }
}
```

`UserOnboardingState`:

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserOnboardingState extends Model
{
    protected $table = 'user_onboarding_states';

    protected $primaryKey = 'user_id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = ['user_id', 'current_step', 'completed_at'];

    protected function casts(): array
    {
        return ['completed_at' => 'datetime'];
    }
}
```

Replace `UserFactory::definition()` with columns that exist:

```php
return [
    'email' => fake()->unique()->safeEmail(),
    'password_hash' => static::$password ??= Hash::make('password'),
    'status' => 'active',
    'email_verified_at' => now(),
];
```

Keep `unverified()` setting `email_verified_at` to null.

- [ ] **Step 4: Run tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=FoundationMigrationTest
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 2: Register endpoint

**Files:**
- Create: `api/app/Http/Requests/RegisterRequest.php`
- Create: `api/app/Actions/SyncOnboardingPreferences.php`
- Create: `api/app/Http/Controllers/Api/V1/AuthController.php`
- Create: `api/app/Http/Resources/MeResource.php`
- Modify: `api/routes/api.php`
- Modify: `api/bootstrap/app.php`
- Test: `api/tests/Feature/AuthRegisterTest.php`

**Interfaces:**
- Consumes: `User`, `Profile`, `SyncOnboardingPreferences::handle(User $user, array $payload): void`
- Produces: `POST /api/v1/auth/register` returns `{ data: { token, user } }`

- [ ] **Step 1: Write the failing tests**

`api/tests/Feature/AuthRegisterTest.php`:

```php
<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Auth\Notifications\VerifyEmail;
use Illuminate\Foundation\Testing\RefreshDatabase;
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
}
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=AuthRegisterTest
```

Expected: FAIL, route missing

- [ ] **Step 3: Implement register**

Include validation `errors` in API 422 responses in `bootstrap/app.php` by adding `'errors' => $e->errors()` when `$e instanceof ValidationException`. Keep `code`, `message`, `request_id`.

`RegisterRequest` rules:

```php
return [
    'display_name' => ['required', 'string', 'min:1', 'max:80'],
    'email' => ['required', 'email'],
    'password' => ['required', 'string', 'min:8', 'confirmed'],
    'location_evidence_consent' => ['accepted'],
    'terms_accepted' => ['accepted'],
    'terms_version' => ['required', 'in:2026-12-26'],
    'onboarding' => ['sometimes', 'array'],
    'onboarding.categories' => ['sometimes', 'array'],
    'onboarding.categories.*' => ['in:peak,trail,camp,viewpoint,waterfall,landmark'],
    'onboarding.difficulties' => ['sometimes', 'array'],
    'onboarding.difficulties.*' => ['in:minor,major,technical'],
    'onboarding.home_region' => ['nullable', 'in:NCR,CAR,Region I,Region II,Region III,Region IV-A,MIMAROPA,Region V,Region VI,NIR,Region VII,Region VIII,Region IX,Region X,Region XI,Region XII,Region XIII,BARMM'],
];
```

Do not use Laravel's unique email rule. In the controller, if `User::query()->whereRaw('lower(email) = ?', [strtolower($email)])->whereNull('deleted_at')->exists()`, throw `ValidationException::withMessages(['email' => 'Could not create the account.'])` and set the JSON message to `Could not create the account.`

`SyncOnboardingPreferences::handle`:

```php
public function handle(User $user, array $payload): void
{
    $categories = array_values(array_unique($payload['categories'] ?? []));
    $difficulties = array_values(array_unique($payload['difficulties'] ?? []));
    $homeRegion = $payload['home_region'] ?? null;

    DB::table('user_category_preferences')->where('user_id', $user->id)->delete();
    DB::table('user_difficulty_preferences')->where('user_id', $user->id)->delete();

    foreach ($categories as $category) {
        DB::table('user_category_preferences')->insert([
            'user_id' => $user->id,
            'category' => $category,
            'created_at' => now(),
        ]);
    }
    foreach ($difficulties as $difficulty) {
        DB::table('user_difficulty_preferences')->insert([
            'user_id' => $user->id,
            'difficulty' => $difficulty,
            'created_at' => now(),
        ]);
    }

    $user->profile()->update(['home_region' => $homeRegion]);
    $user->onboardingState()->updateOrCreate(
        ['user_id' => $user->id],
        ['current_step' => 4, 'completed_at' => now()],
    );
}
```

Register transaction:

```php
$user = DB::transaction(function () use ($data, $sync) {
    $user = User::query()->create([
        'email' => strtolower($data['email']),
        'password_hash' => Hash::make($data['password']),
        'location_evidence_consent_at' => now(),
        'terms_accepted_at' => now(),
        'terms_version' => '2026-12-26',
    ]);
    $user->profile()->create([
        'user_id' => $user->id,
        'display_name' => $data['display_name'],
    ]);
    $sync->handle($user, $data['onboarding'] ?? []);
    return $user->fresh(['profile']);
});
$user->sendEmailVerificationNotification();
$token = $user->createToken('mobile')->plainTextToken;
return response()->json(['data' => ['token' => $token, 'user' => new MeResource($user)]], 201);
```

`MeResource` returns `id`, `email`, `display_name`, `home_region`, `email_verified_at`, `location_evidence_consent_at`.

Route: `Route::post('/auth/register', [AuthController::class, 'register']);`

Add this rollback test to `AuthRegisterTest`:

```php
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
```

- [ ] **Step 4: Run tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=AuthRegisterTest
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 3: Login, me, logout, rate limits

**Files:**
- Create: `api/app/Http/Requests/LoginRequest.php`
- Modify: `api/app/Http/Controllers/Api/V1/AuthController.php`
- Create: `api/app/Http/Controllers/Api/V1/MeController.php`
- Modify: `api/routes/api.php`
- Modify: `api/app/Providers/AppServiceProvider.php`
- Test: `api/tests/Feature/AuthLoginTest.php`
- Test: `api/tests/Feature/AuthSessionTest.php`

**Interfaces:**
- Consumes: Task 2 token shape
- Produces: `POST /auth/login`, `POST /auth/logout`, `GET /me`

- [ ] **Step 1: Write the failing tests**

`AuthLoginTest`:

```php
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
```

`AuthSessionTest`:

```php
public function test_me_requires_token(): void
{
    $this->getJson('/api/v1/me')->assertUnauthorized();
}

public function test_logout_revokes_current_token(): void
{
    $user = User::factory()->create();
    $user->profile()->create(['user_id' => $user->id, 'display_name' => 'Ada']);
    $token = $user->createToken('mobile')->plainTextToken;

    $this->withToken($token)->postJson('/api/v1/auth/logout')->assertOk();
    $this->withToken($token)->getJson('/api/v1/me')->assertUnauthorized();
}
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter='AuthLoginTest|AuthSessionTest'
```

Expected: FAIL

- [ ] **Step 3: Implement login, me, logout, rate limits**

Login: find user by `lower(email)`, `Hash::check($password, $user->password_hash)`, reject deleted/suspended with the same generic 401 message `Email or password is incorrect.`

`AppServiceProvider::boot`:

```php
RateLimiter::for('auth', function (Request $request) {
    return Limit::perMinute(5)->by($request->ip());
});
```

Apply `middleware('throttle:auth')` to register and login.

`GET /me` and `POST /auth/logout` use `auth:sanctum`. Logout deletes `$request->user()->currentAccessToken()`.

- [ ] **Step 4: Run tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter='AuthLoginTest|AuthSessionTest|AuthRegisterTest'
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 4: Idempotent onboarding sync

**Files:**
- Create: `api/app/Http/Requests/SyncOnboardingRequest.php`
- Modify: `api/app/Http/Controllers/Api/V1/MeController.php`
- Modify: `api/routes/api.php`
- Test: `api/tests/Feature/OnboardingSyncTest.php`

**Interfaces:**
- Consumes: `SyncOnboardingPreferences::handle`
- Produces: `PUT /api/v1/me/onboarding`

- [ ] **Step 1: Write the failing test**

```php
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
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=OnboardingSyncTest
```

Expected: FAIL

- [ ] **Step 3: Implement PUT /me/onboarding**

Validate the same category, difficulty, and home_region rules as register. Empty arrays are allowed. Call `SyncOnboardingPreferences`. Return `MeResource`.

- [ ] **Step 4: Run Laravel tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 5: Flutter failure fields, draft clear, auth data layer

**Files:**
- Modify: `mobile/lib/core/error/failure.dart`
- Modify: `mobile/lib/core/network/api_client.dart`
- Modify: `mobile/lib/features/onboarding/domain/repositories/onboarding_repository.dart`
- Modify: `mobile/lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`
- Modify: `mobile/lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`
- Create: auth domain/data files listed in the file map
- Test: `mobile/test/core/api_client_test.dart`
- Test: `mobile/test/features/onboarding/onboarding_repository_test.dart`

**Interfaces:**
- Consumes: `ApiClient`, `SecureTokenStore`, `OnboardingRepository`
- Produces:
  - `Failure.fields` as `Map<String, List<String>>`
  - `OnboardingRepository.clear()`
  - `AuthRepository.register`, `signIn`, `restore`, `signOut`, `syncOnboarding`

- [ ] **Step 1: Write failing tests**

In `api_client_test.dart`, add a 422 body with `errors: { email: ['Required'] }` and expect `failure.fields['email']`.

In `onboarding_repository_test.dart`, save a draft, call `clear()`, expect `load()` to return `OnboardingDraft.initial()`.

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/api_client_test.dart test/features/onboarding/onboarding_repository_test.dart
```

Expected: FAIL

- [ ] **Step 3: Implement data layer**

Extend `Failure` with `this.fields = const {}`. Parse `errors` in `ApiClient._failureFromError`.

`OnboardingLocalDataSource.clear()` deletes the `local` row. Repository `clear()` maps errors to `Failure`.

`AuthRemoteDataSource` methods wrap `ApiClient` and rethrow `Failure`.

`AuthRepositoryImpl`:

- `register` posts `/auth/register`, writes token, returns `AuthSession`
- `signIn` posts `/auth/login`, writes token
- `restore` reads token; if empty return null; `GET /me`; on `unauthenticated` clear token and return null; on `offline` return `AuthSession.cached()`
- `signOut` posts `/auth/logout` when possible, always clears token
- `syncOnboarding` puts `/me/onboarding` from the local draft, then `OnboardingRepository.clear()`

`AuthSession`:

```dart
class AuthSession {
  const AuthSession({
    required this.id,
    required this.email,
    required this.displayName,
    this.homeRegion,
    this.emailVerifiedAt,
    this.cached = false,
  });

  const AuthSession.cached()
      : id = '',
        email = '',
        displayName = '',
        homeRegion = null,
        emailVerifiedAt = null,
        cached = true;
}
```

- [ ] **Step 4: Run tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/api_client_test.dart test/features/onboarding/onboarding_repository_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 6: Auth Bloc

**Files:**
- Create: `mobile/lib/features/auth/presentation/bloc/auth_event.dart`
- Create: `mobile/lib/features/auth/presentation/bloc/auth_state.dart`
- Create: `mobile/lib/features/auth/presentation/bloc/auth_bloc.dart`
- Test: `mobile/test/features/auth/auth_bloc_test.dart`

**Interfaces:**
- Consumes: restore, register, signIn, signOut, syncOnboarding use cases
- Produces: `AuthState.unknown | unauthenticated | submitting | authenticated | failure`

- [ ] **Step 1: Write the failing tests**

Cover:

- restore with no token emits unauthenticated
- restore with valid `/me` emits authenticated
- restore 401 emits unauthenticated
- restore offline emits authenticated cached session
- register success emits authenticated and syncs
- register sync failure stays authenticated and sets `syncPending`
- login generic failure emits failure with `Email or password is incorrect.`
- logout emits unauthenticated

Use fake repositories. No HTTP.

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/auth/auth_bloc_test.dart
```

Expected: FAIL, library missing

- [ ] **Step 3: Implement Auth Bloc**

```dart
sealed class AuthEvent {
  const AuthEvent();
}

class AuthRestoreRequested extends AuthEvent {
  const AuthRestoreRequested();
}

class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.displayName,
    required this.email,
    required this.password,
  });
  final String displayName;
  final String email;
  final String password;
}

class AuthSignInSubmitted extends AuthEvent {
  const AuthSignInSubmitted({required this.email, required this.password});
  final String email;
  final String password;
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthSyncRetryRequested extends AuthEvent {
  const AuthSyncRetryRequested();
}

enum AuthStatus { unknown, unauthenticated, submitting, authenticated, failure }

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.failure,
    this.syncPending = false,
  });
  final AuthStatus status;
  final AuthSession? session;
  final Failure? failure;
  final bool syncPending;
}
```

Register payload includes display name, email, password, consent true, terms true, terms version `2026-12-26`, and the current local draft as `onboarding`. Load that draft with `LoadOnboardingDraft` inside the register use case.

After register or sign-in, call sync. If sync throws, stay authenticated with `syncPending: true`. Retry uses `AuthSyncRetryRequested`.

Map `unauthenticated` login failures to message `Email or password is incorrect.` Map `rate_limited` to `Too many attempts. Try again later.`

- [ ] **Step 4: Run test**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/auth/auth_bloc_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 7: Auth screens, routing, strings

**Files:**
- Create: auth pages listed in the file map
- Modify: `mobile/lib/l10n/app_en.arb`
- Modify: `mobile/lib/core/di/injection.dart`
- Modify: `mobile/lib/core/router/app_router.dart`
- Modify: `mobile/lib/main.dart`
- Modify: `mobile/test/core/injection_test.dart`
- Modify: `mobile/test/features/onboarding/onboarding_page_test.dart`
- Modify: `mobile/test/widget_test.dart`
- Modify: `mobile/test/l10n/app_localizations_test.dart`
- Create: `mobile/test/features/auth/auth_pages_test.dart`
- Delete: `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`

**Interfaces:**
- Consumes: `AuthBloc`
- Produces: auth gate, register, consent, sign-in, privacy, placeholder home

- [ ] **Step 1: Write failing widget tests**

`auth_pages_test.dart`:

- Auth gate shows Register and Sign in, no climb, no permission dialog
- Register Continue without matching passwords shows a field error and does not open consent
- Consent Agree is required; Decline stays on consent and creates no request
- Privacy notice link opens the in-app page with GPS 12-month retention copy
- Sign in with a fake 401 shows `Email or password is incorrect.`
- Successful fake login opens `Foundation ready` and Sign out

Update onboarding skip tests to expect the auth gate Register / Sign in buttons.

Launch restore: seed a token in a fake store and a fake `/me`; expect `Foundation ready` and no Register flash. This needs `configureDependencies` to accept optional fakes, or tests override GetIt after configure.

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter gen-l10n
flutter test test/features/auth/auth_pages_test.dart test/features/onboarding/onboarding_page_test.dart
```

Expected: FAIL

- [ ] **Step 3: Implement screens and routing**

Add arb keys:

```json
"displayName": "Display name",
"email": "Email",
"password": "Password",
"passwordConfirmation": "Confirm password",
"agreeConsent": "Agree",
"declineConsent": "Not now",
"privacyNotice": "Privacy notice",
"consentTitle": "Location and summit evidence",
"consentBody": "taraG uses your location and summit evidence to verify climbs. Raw GPS evidence is kept 12 months, then reduced to the verified result.",
"acceptTerms": "I accept the terms",
"signOut": "Sign out",
"invalidCredentials": "Email or password is incorrect.",
"couldNotCreateAccount": "Could not create the account.",
"tooManyAttempts": "Too many attempts. Try again later.",
"retrySync": "Retry"
```

Screens are plain `Scaffold` with `TaragColors`. Inputs use `border`. Primary buttons use `FilledButton`. Password fields have a visibility toggle. Disable submit while `AuthStatus.submitting`.

`AppRouter`:

- Provide `AuthBloc` at app level in `main.dart` with `BlocProvider(create: (_) => getIt<AuthBloc>()..add(const AuthRestoreRequested()))`
- `/` launch: if auth unknown, empty scaffold; if authenticated, `PlaceholderHomePage`; if unauthenticated, existing onboarding/auth-gate split
- `/auth` opens `AuthGatePage`
- Register, consent, sign-in, privacy are named routes or `Navigator.push` from the gate

Placeholder home shows `placeholderHome` and Sign out.

Onboarding still hands off to `/auth`.

Register `AuthBloc` as a factory or lazy singleton. Prefer lazy singleton so restore survives route changes.

- [ ] **Step 4: Run Flutter and Laravel tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test
```

Expected: PASS

- [ ] **Step 5: Analyze**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter analyze lib test
```

Expected: No issues found

- [ ] **Step 6: Hot reload if a Flutter app is running**

Connect with the Dart tooling daemon if needed. If a Dart app is connected, hot reload or hot restart. If none is running, record that.

- [ ] **Step 7: Commit**

Skip unless the user asks.

---

### Task 8: Slice verification

- [ ] **Step 1: Confirm out-of-scope items are absent**

Search `api/` and `mobile/lib` for Google, Apple, forgot-password, logout-all, and account deletion routes. Expected: none of those ship in this slice.

- [ ] **Step 2: Confirm acceptance checklist**

- Register creates one user/profile and syncs onboarding
- Invalid credentials do not reveal whether an email exists
- Session restoration routes without flashing authenticated screens
- Login and registration stay online-only
- Consent is required before the account is created
- Privacy notice is linked in-app
- Verification email is sent; unverified users can use the app
- Sign out revokes the current token

- [ ] **Step 3: Commit**

Skip unless the user asks.
