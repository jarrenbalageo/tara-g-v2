# Password Reset and Logout-All Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let a signed-out user reset a password with an emailed broker token, revoke every access token on reset, and expose logout-all on the API.

**Architecture:** Laravel password broker stores hashed tokens in `password_reset_tokens`. Forgot-password always returns the same success. Reset writes `password_hash` and deletes every Sanctum token. Flutter Auth Bloc owns forgot-password and reset-password. Logout-all is API only.

**Tech Stack:** Laravel 13, Sanctum 4, PostgreSQL, Flutter, flutter_bloc, GetIt, existing `ApiClient`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-27-password-reset-logout-all-design.md`
- Scope: password reset in the app, reset token revocation, logout-all API
- No Google, Apple, account deletion, logout-all UI, phone OTP, or account linking
- Laravel password broker. Schema contract uses `email`, hashed `token`, `created_at`
- Email the broker token. User enters email, token, and new password in the app
- After reset, return to Sign in. Do not issue a new access token
- Forgot-password always returns `{ "data": { "ok": true } }`
- Token lifetime 60 minutes. Same-email resend waits 60 seconds
- Reset failure message is exactly `Could not reset the password.`
- Forgot-password confirmation is exactly `If that email can be reset, we sent a token.`
- Auth screens use `bg`, `surface`, `text`, `primary`, `border`. No climb scene
- Tokens never go in Drift. Reset calls never write `SecureTokenStore`
- Password reset stays online-only
- Every HTTP call uses try/catch
- Launch copy is plain English from `mobile/lib/l10n/app_en.arb`
- JSON errors stay `{ "code", "message", "request_id" }`. Validation may also include `errors`
- Rate-limit forgot-password and reset-password: 5 attempts per minute per IP
- Never log passwords, reset tokens, access tokens, or full request bodies
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Do not mark Onboarding or Login Status Done

## File map

Create:

- `api/database/migrations/2026_12_27_000004_create_password_reset_tokens_table.php`
- `api/app/Notifications/ResetPasswordNotification.php`
- `api/app/Http/Requests/ForgotPasswordRequest.php`
- `api/app/Http/Requests/ResetPasswordRequest.php`
- `api/tests/Feature/AuthPasswordResetTest.php`
- `api/tests/Feature/AuthLogoutAllTest.php`
- `mobile/lib/features/auth/domain/usecases/request_password_reset.dart`
- `mobile/lib/features/auth/domain/usecases/reset_password.dart`
- `mobile/lib/features/auth/presentation/pages/forgot_password_page.dart`
- `mobile/lib/features/auth/presentation/pages/reset_password_page.dart`

Modify:

- `database/schema/00-02-authentication.sql`
- `api/app/Models/User.php`
- `api/app/Http/Controllers/Api/V1/AuthController.php`
- `api/routes/api.php`
- `api/bootstrap/app.php`
- `api/tests/Feature/FoundationMigrationTest.php`
- `mobile/lib/features/auth/domain/repositories/auth_repository.dart`
- `mobile/lib/features/auth/data/datasources/auth_remote_data_source.dart`
- `mobile/lib/features/auth/data/repositories/auth_repository_impl.dart`
- `mobile/lib/features/auth/presentation/bloc/auth_bloc.dart`
- `mobile/lib/features/auth/presentation/bloc/auth_event.dart`
- `mobile/lib/features/auth/presentation/pages/sign_in_page.dart`
- `mobile/lib/core/di/injection.dart`
- `mobile/lib/core/router/app_router.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/test/features/auth/auth_bloc_test.dart`
- `mobile/test/features/auth/auth_repository_test.dart`
- `mobile/test/features/auth/auth_pages_test.dart`

---

### Task 1: Password reset schema and notification

**Files:**
- Create: `api/database/migrations/2026_12_27_000004_create_password_reset_tokens_table.php`
- Create: `api/app/Notifications/ResetPasswordNotification.php`
- Modify: `database/schema/00-02-authentication.sql`
- Modify: `api/app/Models/User.php`
- Modify: `api/tests/Feature/FoundationMigrationTest.php`

**Interfaces:**
- Consumes: existing `users` table and `User` model
- Produces: table `password_reset_tokens` with `email`, `token`, `created_at`; `User` implements `CanResetPassword`; `ResetPasswordNotification` with public `string $token`

- [ ] **Step 1: Write the failing test**

Add to `FoundationMigrationTest`:

```php
public function test_password_reset_tokens_table_matches_laravel_broker(): void
{
    $this->assertTrue(Schema::hasTable('password_reset_tokens'));
    $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'email'));
    $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'token'));
    $this->assertTrue(Schema::hasColumn('password_reset_tokens', 'created_at'));
    $this->assertFalse(Schema::hasColumn('password_reset_tokens', 'user_id'));
    $this->assertFalse(Schema::hasColumn('password_reset_tokens', 'token_digest'));
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd api && php artisan test --filter=test_password_reset_tokens_table_matches_laravel_broker`

Expected: FAIL, table missing

- [ ] **Step 3: Write minimal implementation**

Replace the `password_reset_tokens` block in `database/schema/00-02-authentication.sql` with:

```sql
CREATE TABLE IF NOT EXISTS password_reset_tokens (
    email varchar(255) PRIMARY KEY,
    token varchar(255) NOT NULL,
    created_at timestamptz
);
```

Keep `user_auth_identities` unchanged.

Create `api/database/migrations/2026_12_27_000004_create_password_reset_tokens_table.php`:

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('CREATE TABLE IF NOT EXISTS password_reset_tokens (
            email varchar(255) PRIMARY KEY,
            token varchar(255) NOT NULL,
            created_at timestamptz
        )');
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS password_reset_tokens');
    }
};
```

Create `api/app/Notifications/ResetPasswordNotification.php`:

```php
<?php

namespace App\Notifications;

use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class ResetPasswordNotification extends Notification
{
    public function __construct(public string $token) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Reset your taraG password')
            ->line($this->token);
    }
}
```

Update `User` to implement `Illuminate\Contracts\Auth\CanResetPassword` and use `Illuminate\Auth\Passwords\CanResetPassword`. Override:

```php
public function sendPasswordResetNotification($token): void
{
    $this->notify(new \App\Notifications\ResetPasswordNotification($token));
}

public function getEmailForPasswordReset(): string
{
    return (string) $this->email;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd api && php artisan test --filter=FoundationMigrationTest`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 2: Forgot-password endpoint

**Files:**
- Create: `api/app/Http/Requests/ForgotPasswordRequest.php`
- Create: `api/tests/Feature/AuthPasswordResetTest.php`
- Modify: `api/app/Http/Controllers/Api/V1/AuthController.php`
- Modify: `api/routes/api.php`

**Interfaces:**
- Consumes: `User::sendPasswordResetNotification`, `password_reset_tokens`, `ResetPasswordNotification`
- Produces: `POST /api/v1/auth/forgot-password` always `{ "data": { "ok": true } }`

- [ ] **Step 1: Write the failing test**

Create `api/tests/Feature/AuthPasswordResetTest.php`:

```php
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
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd api && php artisan test --filter=AuthPasswordResetTest`

Expected: FAIL, route missing

- [ ] **Step 3: Write minimal implementation**

`ForgotPasswordRequest` rules: `'email' => ['required', 'email']`.

`AuthController::forgotPassword`:

```php
public function forgotPassword(ForgotPasswordRequest $request)
{
    $email = strtolower($request->validated('email'));
    $user = User::query()
        ->whereRaw('lower(email) = ?', [$email])
        ->whereNull('deleted_at')
        ->first();

    if (
        $user !== null
        && ! in_array($user->status, ['suspended', 'deleted'], true)
        && filled($user->password_hash)
    ) {
        $broker = \Illuminate\Support\Facades\Password::broker();
        if (! $broker->getRepository()->recentlyCreatedToken($user)) {
            $token = $broker->createToken($user);
            try {
                $user->sendPasswordResetNotification($token);
            } catch (\Throwable $e) {
                \Illuminate\Support\Facades\Log::error('password_reset_email_failed', [
                    'user_id' => $user->id,
                    'exception' => $e::class,
                ]);
            }
        }
    }

    return response()->json(['data' => ['ok' => true]]);
}
```

If the Dispatcher mock does not intercept `$user->notify()`, catch inside `sendPasswordResetNotification` instead and keep the same log keys. The mail-failure test must still pass.

Add route:

```php
Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:auth');
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd api && php artisan test --filter=AuthPasswordResetTest`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 3: Reset-password and logout-all

**Files:**
- Create: `api/app/Http/Requests/ResetPasswordRequest.php`
- Create: `api/tests/Feature/AuthLogoutAllTest.php`
- Modify: `api/tests/Feature/AuthPasswordResetTest.php`
- Modify: `api/app/Http/Controllers/Api/V1/AuthController.php`
- Modify: `api/routes/api.php`
- Modify: `api/bootstrap/app.php`

**Interfaces:**
- Consumes: broker tokens from Task 2, `User` password hash, Sanctum tokens
- Produces: `POST /api/v1/auth/reset-password`, `POST /api/v1/auth/logout-all`

- [ ] **Step 1: Write the failing tests**

Add to `AuthPasswordResetTest`:

```php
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
```

Create `AuthLogoutAllTest`:

```php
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
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd api && php artisan test --filter='AuthPasswordResetTest|AuthLogoutAllTest'`

Expected: FAIL, reset and logout-all routes missing

- [ ] **Step 3: Write minimal implementation**

`ResetPasswordRequest` rules:

```php
'email' => ['required', 'email'],
'token' => ['required', 'string'],
'password' => ['required', 'string', 'min:8', 'confirmed'],
```

In `bootstrap/app.php` ValidationException branch, if flattened errors contain `Could not reset the password.`, set `$message` to that string. Keep the existing register message check.

`AuthController::resetPassword`:

```php
public function resetPassword(ResetPasswordRequest $request)
{
    $data = $request->validated();
    $email = strtolower($data['email']);
    $user = User::query()
        ->whereRaw('lower(email) = ?', [$email])
        ->whereNull('deleted_at')
        ->first();

    $failed = fn () => throw \Illuminate\Validation\ValidationException::withMessages([
        'email' => 'Could not reset the password.',
    ]);

    if (
        $user === null
        || in_array($user->status, ['suspended', 'deleted'], true)
        || blank($user->password_hash)
    ) {
        $failed();
    }

    $status = \Illuminate\Support\Facades\Password::broker()->reset(
        [
            'email' => $email,
            'token' => $data['token'],
            'password' => $data['password'],
            'password_confirmation' => $data['password_confirmation'],
        ],
        function (User $user, string $password) {
            $user->forceFill(['password_hash' => \Illuminate\Support\Facades\Hash::make($password)])->save();
            $user->tokens()->delete();
        }
    );

    if ($status !== \Illuminate\Support\Facades\Password::PASSWORD_RESET) {
        $failed();
    }

    return response()->json(['data' => ['ok' => true]]);
}

public function logoutAll(\Illuminate\Http\Request $request)
{
    $request->user()->tokens()->delete();

    return response()->json(['data' => ['ok' => true]]);
}
```

Routes:

```php
Route::post('/auth/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:auth');
Route::post('/auth/logout-all', [AuthController::class, 'logoutAll'])->middleware('auth:sanctum');
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd api && php artisan test --filter='AuthPasswordResetTest|AuthLogoutAllTest|AuthLoginTest|AuthSessionTest|AuthRegisterTest'`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 4: Flutter reset data layer

**Files:**
- Create: `mobile/lib/features/auth/domain/usecases/request_password_reset.dart`
- Create: `mobile/lib/features/auth/domain/usecases/reset_password.dart`
- Modify: `mobile/lib/features/auth/domain/repositories/auth_repository.dart`
- Modify: `mobile/lib/features/auth/data/datasources/auth_remote_data_source.dart`
- Modify: `mobile/lib/features/auth/data/repositories/auth_repository_impl.dart`
- Modify: `mobile/test/features/auth/auth_repository_test.dart`
- Modify: `mobile/test/features/auth/auth_bloc_test.dart`

**Interfaces:**
- Consumes: `POST /api/v1/auth/forgot-password`, `POST /api/v1/auth/reset-password`
- Produces: `AuthRepository.requestPasswordReset(email)`, `AuthRepository.resetPassword(...)`, `RequestPasswordReset`, `ResetPassword`

- [ ] **Step 1: Write the failing test**

Add to `auth_repository_test.dart`:

```dart
test('requestPasswordReset posts email and does not store a token', () async {
  final repo = repoWith(
    MockClient((request) async {
      expect(request.url.path, '/api/v1/auth/forgot-password');
      expect(jsonDecode(request.body)['email'], 'ada@example.com');
      return http.Response('{"data":{"ok":true}}', 200);
    }),
  );

  await repo.requestPasswordReset('ada@example.com');
  expect(await tokens.read(), isNull);
});

test('resetPassword posts token and password and does not store a token', () async {
  final repo = repoWith(
    MockClient((request) async {
      expect(request.url.path, '/api/v1/auth/reset-password');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['token'], 'plain-token');
      expect(body['password'], 'new-password');
      return http.Response('{"data":{"ok":true}}', 200);
    }),
  );

  await repo.resetPassword(
    email: 'ada@example.com',
    token: 'plain-token',
    password: 'new-password',
    passwordConfirmation: 'new-password',
  );
  expect(await tokens.read(), isNull);
});
```

Add empty `requestPasswordReset` and `resetPassword` methods to `FakeAuthRepository` so existing Bloc tests still compile after the interface change. Those methods can throw `UnimplementedError` until Task 5.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd mobile && flutter test test/features/auth/auth_repository_test.dart`

Expected: FAIL, methods missing

- [ ] **Step 3: Write minimal implementation**

Add to `AuthRepository`:

```dart
Future<void> requestPasswordReset(String email);
Future<void> resetPassword({
  required String email,
  required String token,
  required String password,
  required String passwordConfirmation,
});
```

Remote:

```dart
Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> body) {
  return _call(() => _api.post('/api/v1/auth/forgot-password', body: body));
}

Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> body) {
  return _call(() => _api.post('/api/v1/auth/reset-password', body: body));
}
```

Repository methods wrap remote calls in try/catch, rethrow `Failure`, and never write the token store.

Use cases call the repository with the same named arguments.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd mobile && flutter test test/features/auth/auth_repository_test.dart`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 5: Auth Bloc reset events

**Files:**
- Modify: `mobile/lib/features/auth/presentation/bloc/auth_event.dart`
- Modify: `mobile/lib/features/auth/presentation/bloc/auth_bloc.dart`
- Modify: `mobile/lib/core/di/injection.dart`
- Modify: `mobile/test/features/auth/auth_bloc_test.dart`

**Interfaces:**
- Consumes: `RequestPasswordReset`, `ResetPassword`
- Produces: `AuthForgotPasswordSubmitted`, `AuthResetPasswordSubmitted`. Success emits `AuthStatus.unauthenticated`. Reset failure message is `Could not reset the password.`

- [ ] **Step 1: Write the failing tests**

```dart
test('forgot password success emits unauthenticated', () async {
  bloc.add(const AuthForgotPasswordSubmitted(email: 'ada@example.com'));
  final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
  expect(state.failure, isNull);
  expect(auth.forgotEmails, ['ada@example.com']);
});

test('reset password success emits unauthenticated', () async {
  bloc.add(const AuthResetPasswordSubmitted(
    email: 'ada@example.com',
    token: 'plain-token',
    password: 'new-password',
  ));
  final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
  expect(state.session, isNull);
});

test('reset password failure is generic', () async {
  auth.resetError = const Failure(code: 'validation', message: 'Could not reset the password.');
  bloc.add(const AuthResetPasswordSubmitted(
    email: 'ada@example.com',
    token: 'bad-token',
    password: 'new-password',
  ));
  final state = await waitFor((s) => s.status == AuthStatus.failure);
  expect(state.failure?.message, 'Could not reset the password.');
});
```

Update `AuthBloc(...)` construction in the test to pass the new use cases. Fake repository records forgot emails and can throw `resetError`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd mobile && flutter test test/features/auth/auth_bloc_test.dart`

Expected: FAIL, events missing

- [ ] **Step 3: Write minimal implementation**

Events:

```dart
class AuthForgotPasswordSubmitted extends AuthEvent {
  const AuthForgotPasswordSubmitted({required this.email});
  final String email;
}

class AuthResetPasswordSubmitted extends AuthEvent {
  const AuthResetPasswordSubmitted({
    required this.email,
    required this.token,
    required this.password,
  });
  final String email;
  final String token;
  final String password;
}
```

Handlers emit submitting, call the use case, then emit unauthenticated. On `Failure`, emit failure. Map `rate_limited` with the existing helper. Map reset `validation` to `Could not reset the password.` when the API message is that string or when fields contain it.

Register GetIt lazy singletons for the two use cases and pass them into `AuthBloc`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd mobile && flutter test test/features/auth/auth_bloc_test.dart`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 6: Reset screens and routing

**Files:**
- Create: `mobile/lib/features/auth/presentation/pages/forgot_password_page.dart`
- Create: `mobile/lib/features/auth/presentation/pages/reset_password_page.dart`
- Modify: `mobile/lib/features/auth/presentation/pages/sign_in_page.dart`
- Modify: `mobile/lib/core/router/app_router.dart`
- Modify: `mobile/lib/l10n/app_en.arb`
- Modify: `mobile/test/features/auth/auth_pages_test.dart`

**Interfaces:**
- Consumes: `AuthForgotPasswordSubmitted`, `AuthResetPasswordSubmitted`
- Produces: routes `/auth/forgot-password` and `/auth/reset-password`

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('Sign in opens Forgot password', (tester) async {
  await _pumpApp(tester);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Forgot password'));
  await tester.pumpAndSettle();
  expect(find.text('Send'), findsOneWidget);
});

testWidgets('Forgot password success opens reset form with email', (tester) async {
  await _pumpApp(
    tester,
    httpClient: MockClient((request) async {
      expect(request.url.path, '/api/v1/auth/forgot-password');
      return http.Response('{"data":{"ok":true}}', 200);
    }),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Forgot password'));
  await tester.pumpAndSettle();
  await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
  await tester.tap(find.widgetWithText(FilledButton, 'Send'));
  await tester.pumpAndSettle();
  expect(find.text('If that email can be reset, we sent a token.'), findsOneWidget);
  expect(find.bySemanticsLabel('Token'), findsOneWidget);
});

testWidgets('Reset success opens Sign in', (tester) async {
  await _pumpApp(
    tester,
    httpClient: MockClient((request) async {
      if (request.url.path == '/api/v1/auth/forgot-password') {
        return http.Response('{"data":{"ok":true}}', 200);
      }
      expect(request.url.path, '/api/v1/auth/reset-password');
      return http.Response('{"data":{"ok":true}}', 200);
    }),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Forgot password'));
  await tester.pumpAndSettle();
  await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
  await tester.tap(find.widgetWithText(FilledButton, 'Send'));
  await tester.pumpAndSettle();
  await tester.enterText(find.bySemanticsLabel('Token'), 'plain-token');
  await tester.enterText(find.bySemanticsLabel('Password'), 'new-password');
  await tester.enterText(find.bySemanticsLabel('Confirm password'), 'new-password');
  await tester.tap(find.widgetWithText(FilledButton, 'Reset password'));
  await tester.pumpAndSettle();
  expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd mobile && flutter test test/features/auth/auth_pages_test.dart`

Expected: FAIL, Forgot password missing

- [ ] **Step 3: Write minimal implementation**

Add arb keys: `forgotPassword`, `sendReset`, `resetPassword`, `token`, `resetSent` = `If that email can be reset, we sent a token.`, `couldNotResetPassword` = `Could not reset the password.`

Run `cd mobile && flutter gen-l10n`.

Sign in: `TextButton` labeled Forgot password that pushes `/auth/forgot-password`.

Forgot page: email field, Send button, on success show `resetSent` and push reset route with the email argument.

Reset page: email, token, password, confirmation. Submit `AuthResetPasswordSubmitted`. On unauthenticated after submitting, `pushNamedAndRemoveUntil` Sign in.

Plain forms. No climb. Disable submit while `AuthStatus.submitting`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd mobile && flutter test test/features/auth/auth_pages_test.dart`

Expected: PASS

- [ ] **Step 5: Commit**

Skip. Do not commit unless the user asks.

---

### Task 7: Slice verification

**Files:**
- Modify: none unless a test fails

**Interfaces:**
- Consumes: Tasks 1-6
- Produces: green Laravel and Flutter suites for this slice

- [ ] **Step 1: Run Laravel tests**

Run: `cd api && php artisan test`

Expected: PASS

- [ ] **Step 2: Run Flutter tests**

Run: `cd mobile && flutter test`

Expected: PASS

- [ ] **Step 3: Confirm out of scope**

Search `api/` and `mobile/lib` for Google, Apple, account deletion routes, and a logout-all button. Expected: none of those ship in this slice. `POST /auth/logout-all` exists. Placeholder home still has only Sign out.

- [ ] **Step 4: Commit**

Skip. Do not commit unless the user asks.
