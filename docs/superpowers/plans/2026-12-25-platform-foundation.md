# Platform Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stand up the monorepo shell: Laravel API core, Flutter app core, PostgreSQL identity tables, Drift opening on launch, a written performance budget, and one localization source.

**Architecture:** Official Laravel and Flutter scaffolds live in `api/` and `mobile/`. Laravel owns UUID identity, request IDs, JSON errors, health, Sanctum wiring, and a sample private route. Flutter owns `ApiClient`, typed failures, GetIt, Drift from the local schema contract, secure token storage, localization, and a placeholder home. Cache-then-network, outbox, GPS, auth screens, and Mapbox widgets wait for later slices.

**Tech Stack:** PHP 8.5.14, Laravel 13, Sanctum, PostgreSQL 18.7 + PostGIS 3.7.1, Flutter 3.50.3, Dart 3.14.3, flutter_bloc, GetIt, Drift, http.

## Global Constraints

- Layout: monorepo `api/` Laravel, `mobile/` Flutter; `database/` and `docs/` stay at root
- Auth depth: thin shell. Sanctum wired. No register/login, Google, Apple, or `/me`
- Bootstrap: official scaffolds on local Homebrew PostgreSQL 18.7 with PostGIS 3.7.1
- Use `/opt/homebrew/opt/postgresql@18/bin/psql`, `createdb`, and `dropdb`
- Offline split: Foundation opens Drift and `core/storage`. No cache reads, outbox replay, or sync
- API prefix `/api/v1`; JSON errors `{ "code", "message", "request_id" }`
- UTC ISO-8601 timestamps; UUID string IDs
- Cursor pagination helpers return `data` + `meta.next_cursor`
- Failure codes: `offline`, `timeout`, `unauthenticated`, `forbidden`, `validation`, `rate_limited`, `server_error`
- Every Flutter HTTP call uses `try/catch`
- Access tokens never go in Drift
- UI and Blocs never call HTTP or SQLite directly
- Feature folders stay empty until their slices
- Launch copy is plain English from one localization source
- Performance budget written now: install under about 50 MB; cold start under 3 seconds on a ~3 GB RAM budget Android phone. Device measurement waits
- Maps: Mapbox free tier is recorded; Mapbox widgets wait for Destination catalog
- First Laravel migration comes from `database/schema/00-foundation.sql`. Do not apply bootstrap SQL to a production database
- Do not commit unless the user asks. This workspace is not a git repository yet
- HTTP/API calls always use try/catch

## File map

Create:

- `api/` Laravel 13 app
- `api/app/Http/Middleware/AssignRequestId.php`
- `api/app/Support/ApiError.php`
- `api/app/Support/CursorPage.php`
- `api/app/Models/User.php`, `Profile.php`, `UserBlock.php`
- `api/app/Policies/ProfilePolicy.php`
- `api/app/Http/Controllers/Api/V1/HealthController.php`
- `api/database/migrations/2026_12_25_000001_create_foundation_tables.php`
- `api/database/migrations/2026_12_25_000002_create_personal_access_tokens_table.php`
- `api/routes/api.php`
- `api/tests/Feature/HealthTest.php`
- `api/tests/Feature/RequestIdAndErrorShapeTest.php`
- `api/tests/Feature/PrivateRouteAuthTest.php`
- `api/tests/Feature/FoundationMigrationTest.php`
- `mobile/` Flutter app
- `mobile/lib/core/error/failure.dart`
- `mobile/lib/core/error/exception_mapper.dart`
- `mobile/lib/core/network/api_client.dart`
- `mobile/lib/core/storage/app_database.dart`
- `mobile/lib/core/storage/secure_token_store.dart`
- `mobile/lib/core/di/injection.dart`
- `mobile/lib/core/bloc/app_bloc_observer.dart`
- `mobile/lib/core/router/app_router.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/lib/features/.gitkeep` placeholder only if needed; otherwise leave `features/` empty
- `mobile/test/core/exception_mapper_test.dart`
- `mobile/test/core/api_client_test.dart`
- `mobile/test/core/injection_test.dart`
- `mobile/test/core/app_database_test.dart`
- `mobile/test/l10n/app_localizations_test.dart`
- `docs/ops/performance-budget.md`
- `docs/ops/backups.md`
- `docs/ops/crash-reporting.md`
- `docs/ops/privacy-and-retention.md`
- `docs/ops/monthly-costs.md`

Modify:

- `api/.env` and `api/.env.example` for PostgreSQL
- `api/bootstrap/app.php` for middleware, API prefix, exception renderer
- `mobile/pubspec.yaml`, `mobile/lib/main.dart`
- `docs/features/00-platform-foundation.md` only if a command or path in this plan proves wrong

---

### Task 1: Scaffold Laravel API and PostgreSQL config

**Files:**
- Create: `api/` via Composer
- Modify: `api/.env`, `api/.env.example`
- Test: `php artisan --version` and `psql` connection

**Interfaces:**
- Consumes: local PostgreSQL 18.7 on port 5432
- Produces: runnable `api/` app with `DB_CONNECTION=pgsql`, database `tarag`

- [ ] **Step 1: Create the Laravel app**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG
composer create-project laravel/laravel:^13.0 api
```

Expected: `api/artisan` exists and `php api/artisan --version` prints Laravel 13.x

- [ ] **Step 2: Create the local database**

```bash
export PATH="/opt/homebrew/opt/postgresql@18/bin:$PATH"
createdb tarag
psql -d tarag -c "CREATE EXTENSION IF NOT EXISTS pgcrypto; CREATE EXTENSION IF NOT EXISTS postgis;"
```

Expected: both extensions exist. If `tarag` already exists, skip `createdb` and still ensure extensions.

- [ ] **Step 3: Point Laravel at PostgreSQL**

Set these keys in `api/.env` and `api/.env.example`:

```
APP_NAME=taraG
APP_URL=http://localhost:8000
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=tarag
DB_USERNAME=shelbydarlabalageo
DB_PASSWORD=
QUEUE_CONNECTION=database
```

Use the local macOS username if `shelbydarlabalageo` is wrong. Leave password empty for local trust/peer auth.

- [ ] **Step 4: Prove the app boots against PostgreSQL**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan migrate:status
```

Expected: command exits 0 and lists the default Laravel migrations table state. No connection error.

---

### Task 2: Foundation migration, UUID users, Sanctum token table

**Files:**
- Create: `api/database/migrations/2026_12_25_000001_create_foundation_tables.php`
- Create: `api/database/migrations/2026_12_25_000002_create_personal_access_tokens_table.php`
- Modify: `api/app/Models/User.php`
- Test: `api/tests/Feature/FoundationMigrationTest.php`

**Interfaces:**
- Consumes: `database/schema/00-foundation.sql` and Sanctum UUID token contract from `database/schema/00-02-authentication.sql`
- Produces: tables `users`, `user_profiles`, `user_blocks`, `personal_access_tokens`

- [ ] **Step 1: Write the failing migration test**

```php
<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class FoundationMigrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_foundation_tables_exist_with_nullable_credentials(): void
    {
        $this->assertTrue(Schema::hasTable('users'));
        $this->assertTrue(Schema::hasTable('user_profiles'));
        $this->assertTrue(Schema::hasTable('user_blocks'));
        $this->assertTrue(Schema::hasColumn('users', 'email'));
        $this->assertTrue(Schema::hasColumn('users', 'password_hash'));
        $this->assertTrue(Schema::hasColumn('users', 'location_evidence_consent_at'));
        $this->assertTrue(Schema::hasTable('personal_access_tokens'));
    }
}
```

- [ ] **Step 2: Run the test and confirm it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=FoundationMigrationTest
```

Expected: FAIL because the foundation tables do not exist yet.

- [ ] **Step 3: Install Sanctum API scaffolding, then replace default migrations**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan install:api --no-interaction
```

Delete Laravel's default `create_users_table`, `create_password_reset_tokens_table` if present only after the foundation migration replaces users. Keep `jobs` / `cache` migrations.

Write `api/database/migrations/2026_12_25_000001_create_foundation_tables.php` so `up()` runs the SQL from `database/schema/00-foundation.sql` through `DB::unprepared`, and `down()` drops `user_blocks`, `user_profiles`, and `users`.

Write `api/database/migrations/2026_12_25_000002_create_personal_access_tokens_table.php` to create:

```php
Schema::create('personal_access_tokens', function (Blueprint $table) {
    $table->id();
    $table->uuidMorphs('tokenable');
    $table->string('name');
    $table->string('token', 64)->unique();
    $table->text('abilities')->nullable();
    $table->timestampTz('last_used_at')->nullable();
    $table->timestampTz('expires_at')->nullable();
    $table->timestampsTz();
});
```

If `install:api` already published a Sanctum migration, replace its `morphs('tokenable')` with `uuidMorphs('tokenable')` so `tokenable_id` is uuid.

- [ ] **Step 4: Make User use UUID and Sanctum**

`api/app/Models/User.php`:

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasUuids;

    protected $fillable = [
        'email',
        'password_hash',
        'status',
        'email_verified_at',
        'location_evidence_consent_at',
    ];

    protected $hidden = [
        'password_hash',
    ];

    public function getAuthPassword(): string
    {
        return (string) $this->password_hash;
    }

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'location_evidence_consent_at' => 'datetime',
        ];
    }
}
```

- [ ] **Step 5: Re-run the migration test**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter=FoundationMigrationTest
```

Expected: PASS

---

### Task 3: Request ID, JSON errors, health, sample private route

**Files:**
- Create: `api/app/Http/Middleware/AssignRequestId.php`
- Create: `api/app/Support/ApiError.php`
- Create: `api/app/Support/CursorPage.php`
- Create: `api/app/Http/Controllers/Api/V1/HealthController.php`
- Create: `api/app/Models/Profile.php`, `api/app/Models/UserBlock.php`
- Create: `api/app/Policies/ProfilePolicy.php`
- Modify: `api/bootstrap/app.php`, `api/routes/api.php`
- Test: `api/tests/Feature/HealthTest.php`, `RequestIdAndErrorShapeTest.php`, `PrivateRouteAuthTest.php`

**Interfaces:**
- Consumes: User model and Sanctum
- Produces:
  - `AssignRequestId` sets `X-Request-Id`
  - `ApiError::json(string $code, string $message, int $status, string $requestId)`
  - `CursorPage::make(array $data, ?string $nextCursor)`
  - `GET /api/v1/health`
  - `GET /api/v1/private-check` behind `auth:sanctum`

- [ ] **Step 1: Write failing API tests**

`HealthTest.php`:

```php
public function test_health_reports_app_database_and_queue(): void
{
    $response = $this->getJson('/api/v1/health');
    $response->assertOk()
        ->assertJsonPath('data.app', 'ok')
        ->assertJsonPath('data.database', 'ok')
        ->assertJsonPath('data.queue', 'ok');
}
```

`RequestIdAndErrorShapeTest.php`:

```php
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
```

`PrivateRouteAuthTest.php`:

```php
public function test_private_route_rejects_missing_token(): void
{
    $this->getJson('/api/v1/private-check')
        ->assertUnauthorized()
        ->assertJsonPath('code', 'unauthenticated');
}
```

- [ ] **Step 2: Run the tests and confirm they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter='HealthTest|RequestIdAndErrorShapeTest|PrivateRouteAuthTest'
```

Expected: FAIL, routes missing.

- [ ] **Step 3: Implement middleware, error helper, health, and routes**

`AssignRequestId`: read `X-Request-Id` or generate a UUID; store on the request; add the header to the response.

`ApiError::json`:

```php
return response()->json([
    'code' => $code,
    'message' => $message,
    'request_id' => $requestId,
], $status);
```

`HealthController`:

```php
public function show()
{
    try {
        DB::select('select 1');
        $database = 'ok';
    } catch (\Throwable $e) {
        report($e);
        $database = 'error';
    }

    try {
        DB::table('jobs')->limit(1)->get();
        $queue = 'ok';
    } catch (\Throwable $e) {
        report($e);
        $queue = 'error';
    }

    $ok = $database === 'ok' && $queue === 'ok';

    return response()->json([
        'data' => [
            'app' => 'ok',
            'database' => $database,
            'queue' => $queue,
        ],
    ], $ok ? 200 : 503);
}
```

If the default Laravel `jobs` table is missing, run the framework queue migration. Health fails closed with 503 when database or queue is down.

`CursorPage::make`:

```php
return [
    'data' => $data,
    'meta' => ['next_cursor' => $nextCursor],
];
```

Register API routes with prefix `api/v1`. Add `GET /private-check` that returns `{ "data": { "ok": true } }` behind `auth:sanctum`.

In `bootstrap/app.php`, render API exceptions as the JSON contract. Map 401 to `unauthenticated`, 403 to `forbidden`, 422 to `validation`, 429 to `rate_limited`, otherwise `server_error`. Never include tokens, passwords, or GPS in the body.

Create `Profile` and `UserBlock` models matching the foundation tables. `ProfilePolicy` allows a user to view/update only their own profile. No profile HTTP routes in this slice.

Log request IDs. Do not log Authorization headers, passwords, or GPS fields.

- [ ] **Step 4: Re-run the API tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test --filter='HealthTest|RequestIdAndErrorShapeTest|PrivateRouteAuthTest|FoundationMigrationTest'
```

Expected: PASS

- [ ] **Step 5: Smoke health against PostgreSQL**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan migrate --force
php artisan serve --host=127.0.0.1 --port=8000
```

In another shell:

```bash
curl -sS -D - http://127.0.0.1:8000/api/v1/health
```

Expected: HTTP 200, JSON with `data.app`, `data.database`, `data.queue`, and an `X-Request-Id` header.

---

### Task 4: Scaffold Flutter app and core error mapping

**Files:**
- Create: `mobile/` via Flutter
- Create: `mobile/lib/core/error/failure.dart`
- Create: `mobile/lib/core/error/exception_mapper.dart`
- Test: `mobile/test/core/exception_mapper_test.dart`

**Interfaces:**
- Consumes: failure codes from the spec
- Produces: `Failure` and `mapException(Object error)` used by `ApiClient`

- [ ] **Step 1: Create the Flutter app**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG
flutter create --org com.tarag --project-name tarag mobile
```

- [ ] **Step 2: Write the failing mapper test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';

void main() {
  test('maps timeout to timeout failure', () {
    final failure = mapException(TimeoutException('slow'));
    expect(failure.code, 'timeout');
  });

  test('maps socket errors to offline failure', () {
    final failure = mapException(const SocketException('offline'));
    expect(failure.code, 'offline');
  });
}
```

Add the needed `dart:async` and `dart:io` imports.

- [ ] **Step 3: Run the test and confirm it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/exception_mapper_test.dart
```

Expected: FAIL, mapper missing.

- [ ] **Step 4: Implement Failure and mapper**

`failure.dart`:

```dart
class Failure {
  const Failure({required this.code, required this.message, this.requestId});

  final String code;
  final String message;
  final String? requestId;
}
```

`exception_mapper.dart` maps:
- `TimeoutException` → `timeout`
- `SocketException` → `offline`
- HTTP 401 → `unauthenticated`
- HTTP 403 → `forbidden`
- HTTP 422 → `validation`
- HTTP 429 → `rate_limited`
- otherwise → `server_error`

- [ ] **Step 5: Re-run the mapper test**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/exception_mapper_test.dart
```

Expected: PASS

---

### Task 5: ApiClient with timeouts and try/catch

**Files:**
- Create: `mobile/lib/core/network/api_client.dart`
- Modify: `mobile/pubspec.yaml`
- Test: `mobile/test/core/api_client_test.dart`

**Interfaces:**
- Consumes: `mapException`, `Failure`
- Produces: `ApiClient.get(String path)` returning decoded JSON or throwing `Failure`

- [ ] **Step 1: Add packages**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter pub add http flutter_bloc get_it drift drift_flutter sqlite3_flutter_libs flutter_secure_storage
flutter pub add --dev drift_dev build_runner
```

- [ ] **Step 2: Write the failing client tests**

Use `MockClient` from `package:http/testing.dart`:

```dart
test('returns decoded json on 200', () async {
  final client = ApiClient(
    baseUrl: 'http://example.test',
    httpClient: MockClient((request) async {
      expect(request.headers['X-Request-Id'], isNotEmpty);
      return http.Response('{"data":{"app":"ok"}}', 200);
    }),
  );
  final json = await client.get('/api/v1/health');
  expect(json['data']['app'], 'ok');
});

test('maps timeout to Failure', () async {
  final client = ApiClient(
    baseUrl: 'http://example.test',
    timeout: const Duration(milliseconds: 1),
    httpClient: MockClient((request) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return http.Response('{}', 200);
    }),
  );
  expect(() => client.get('/api/v1/health'), throwsA(isA<Failure>()));
});
```

- [ ] **Step 3: Run tests and confirm they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/api_client_test.dart
```

Expected: FAIL, `ApiClient` missing.

- [ ] **Step 4: Implement ApiClient**

```dart
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _http;

  Future<Map<String, dynamic>> get(String path) async {
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    try {
      final response = await _http
          .get(
            Uri.parse('$baseUrl$path'),
            headers: {
              'Accept': 'application/json',
              'X-Request-Id': requestId,
            },
          )
          .timeout(timeout);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 400) {
        throw Failure(
          code: (body['code'] as String?) ?? 'server_error',
          message: (body['message'] as String?) ?? 'Request failed',
          requestId: body['request_id'] as String? ?? requestId,
        );
      }
      return body;
    } catch (error) {
      if (error is Failure) rethrow;
      throw mapException(error);
    }
  }
}
```

Default `baseUrl` for local Android emulator is `http://10.0.2.2:8000`. iOS simulator uses `http://127.0.0.1:8000`.

- [ ] **Step 5: Re-run client tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/api_client_test.dart
```

Expected: PASS

---

### Task 6: Drift store opens with contract tables

**Files:**
- Create: `mobile/lib/core/storage/app_database.dart`
- Test: `mobile/test/core/app_database_test.dart`

**Interfaces:**
- Consumes: `database/local/schema.sql`
- Produces: `AppDatabase.open()` whose tables are `cache_entries`, `cached_destinations`, `cached_checkins`, `cached_saved_destinations`, `outbox_mutations`, `queued_gps_evidence`

- [ ] **Step 1: Write the failing database test**

```dart
test('opens and creates contract tables', () async {
  final db = AppDatabase.memory();
  addTearDown(db.close);
  final names = await db.tableNames();
  expect(
    names,
    containsAll([
      'cache_entries',
      'cached_destinations',
      'cached_checkins',
      'cached_saved_destinations',
      'outbox_mutations',
      'queued_gps_evidence',
    ]),
  );
});
```

- [ ] **Step 2: Run the test and confirm it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/app_database_test.dart
```

Expected: FAIL, database missing.

- [ ] **Step 3: Implement AppDatabase from the local contract**

Define Drift tables that match `database/local/schema.sql` column-for-column, including `queued_gps_evidence.is_mock`, `device_compromised`, `fix_count`, and `dwell_seconds`. Use a memory executor in tests and `drift_flutter` / `NativeDatabase` on device.

`tableNames()` queries `sqlite_master`.

Do not read cached feature rows or enqueue mutations in this slice.

- [ ] **Step 4: Generate Drift code and re-run the test**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
dart run build_runner build --delete-conflicting-outputs
flutter test test/core/app_database_test.dart
```

Expected: PASS

---

### Task 7: GetIt, secure storage, localization, placeholder home

**Files:**
- Create: `mobile/lib/core/storage/secure_token_store.dart`
- Create: `mobile/lib/core/di/injection.dart`
- Create: `mobile/lib/core/bloc/app_bloc_observer.dart`
- Create: `mobile/lib/core/router/app_router.dart`
- Create: `mobile/lib/l10n/app_en.arb`
- Modify: `mobile/lib/main.dart`, `mobile/pubspec.yaml`
- Test: `mobile/test/core/injection_test.dart`, `mobile/test/l10n/app_localizations_test.dart`

**Interfaces:**
- Consumes: `ApiClient`, `AppDatabase`
- Produces: `configureDependencies()`, `SecureTokenStore`, localized placeholder home

- [ ] **Step 1: Write failing DI and localization tests**

```dart
test('registers core services', () async {
  await configureDependencies(database: AppDatabase.memory());
  expect(getIt<ApiClient>(), isA<ApiClient>());
  expect(getIt<AppDatabase>(), isA<AppDatabase>());
  expect(getIt<SecureTokenStore>(), isA<SecureTokenStore>());
});
```

```dart
testWidgets('placeholder home uses localized title', (tester) async {
  await tester.pumpWidget(const TaragApp());
  expect(find.text('taraG'), findsOneWidget);
});
```

- [ ] **Step 2: Run tests and confirm they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/injection_test.dart test/l10n/app_localizations_test.dart
```

Expected: FAIL

- [ ] **Step 3: Implement DI, storage, l10n, and home**

Enable Flutter gen-l10n. `app_en.arb`:

```json
{
  "appTitle": "taraG",
  "placeholderHome": "Foundation ready"
}
```

`SecureTokenStore` wraps `FlutterSecureStorage` with `read()`, `write(String token)`, and `clear()`. Tokens never go in Drift.

`configureDependencies` registers `ApiClient`, `AppDatabase`, and `SecureTokenStore` as lazy singletons.

`main.dart` opens the database, configures GetIt, sets `Bloc.observer = AppBlocObserver()`, and runs `TaragApp` with a placeholder home. No login screen. Router guard treats missing token as unauthenticated and still shows the placeholder home in this slice.

- [ ] **Step 4: Re-run Flutter tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test
```

Expected: PASS

---

### Task 8: Write ops docs required by foundation acceptance

**Files:**
- Create: `docs/ops/performance-budget.md`
- Create: `docs/ops/backups.md`
- Create: `docs/ops/crash-reporting.md`
- Create: `docs/ops/privacy-and-retention.md`
- Create: `docs/ops/monthly-costs.md`

**Interfaces:**
- Consumes: spec operations, privacy, maps, and performance decisions
- Produces: written rules; no production backup cron or live Sentry DSN required in this slice

- [ ] **Step 1: Write the five ops docs**

`performance-budget.md`: install under about 50 MB; cold start under 3 seconds on a budget Android phone with about 3 GB RAM; measurement waits for a runnable Android build; Mapbox SDK size must be checked against the install budget in Destination catalog.

`backups.md`: daily automated PostgreSQL backups, 7–30 day retention, monthly restore test. Include the local restore command:

```bash
export PATH="/opt/homebrew/opt/postgresql@18/bin:$PATH"
pg_dump -d tarag -Fc -f /tmp/tarag.dump
createdb tarag_restore_check
pg_restore -d tarag_restore_check /tmp/tarag.dump
dropdb tarag_restore_check
```

`crash-reporting.md`: use Sentry or Firebase Crashlytics. Choose Sentry unless a Firebase project already exists. DSN stays in env, never in source.

`privacy-and-retention.md`: privacy notice linked in the app and store listing; raw GPS evidence kept 12 months, then reduced to the verified result; consent and account deletion wait for Login and registration.

`monthly-costs.md`: track hosting, Mapbox, and later SMS. Mapbox free tier is 25,000 monthly active users.

- [ ] **Step 2: Confirm the files exist**

```bash
ls /Users/shelbydarlabalageo/Projects/taraG/docs/ops
```

Expected: the five markdown files listed above.

---

### Task 9: Foundation acceptance smoke

**Files:**
- Test: Laravel and Flutter suites already created

**Interfaces:**
- Consumes: Tasks 1–8
- Produces: evidence that foundation acceptance passed

- [ ] **Step 1: Run Laravel tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test
```

Expected: PASS

- [ ] **Step 2: Run Flutter tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test
```

Expected: PASS

- [ ] **Step 3: Confirm out-of-scope items are absent**

Search `api/routes` and `mobile/lib` for register, login, MapWidget, and outbox replay. Expected: no auth screens, no auth endpoints, no Mapbox widget, no outbox sync.

- [ ] **Step 4: Confirm acceptance checklist**

- Monorepo contains runnable `api/` and `mobile/`
- Foundation migration creates identity tables with nullable email and password hash
- `/api/v1/health` reports app, database, and queue
- Responses carry `request_id`; errors use the JSON contract
- Flutter maps transport failures to typed failures
- Drift opens on launch with the local contract tables
- Written performance budget exists
- User-facing strings come from one localization source
- Backup, crash-reporting, privacy-notice, and GPS-retention rules are written
- No register/login screens or auth endpoints ship in this slice
