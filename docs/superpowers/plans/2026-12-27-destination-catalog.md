# Destination Catalog Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace placeholder home with a signed-in catalog list and detail that read verified destinations, filter by category and difficulty, and stay readable offline after the first load.

**Architecture:** Laravel migration creates destinations, aliases, trails, and status events. Public list and detail endpoints return display fields only. Flutter `features/catalog/` owns a list Cubit, detail Bloc, and a repository that writes Drift `cached_destinations`, emits cache first, then refreshes.

**Tech Stack:** Laravel, PostgreSQL/PostGIS, Flutter, flutter_bloc, GetIt, Drift, existing `ApiClient` and `TaragTheme`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-27-destination-catalog-design.md`
- Scope: curated seed, public list and detail, Flutter list and detail, offline after first load
- Six verified curated fixtures. The 30–50 launch pack waits
- Public read APIs. Flutter catalog opens only after sign-in
- Category and difficulty filters, cursor pages. Name search and `bounds` wait
- Plain layout on existing theme tokens. Catalog design pass later
- Sign out on the catalog list app bar. Retry appears there only when onboarding sync is pending
- Typed Drift `cached_destinations`. Emit cache first, then refresh
- No OSM import, admin, Mapbox, closure reports, saves, photos, or guest browsing
- Missing registration, guide, or fees: JSON `null`. The app displays `unknown`
- Stale or missing `checked_at`: public `access_status` is `unknown`
- Page size 20. Order `name`, then `id`. Envelope `{ "data", "meta.next_cursor" }`
- JSON errors stay `{ "code", "message", "request_id" }`. Catalog 404 uses `code` `not_found`
- Every HTTP call uses try/catch
- Launch copy is plain English from `mobile/lib/l10n/app_en.arb`
- Never return `source_ref`, `curated_fields`, or import payloads
- Never log full request bodies
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Do not mark Destination catalog or Login Status Done

## File map

Create:

- `api/database/migrations/2026_12_27_000005_create_destination_catalog_tables.php`
- `api/app/Models/Destination.php`
- `api/app/Models/DestinationTrail.php`
- `api/app/Support/PublicAccessStatus.php`
- `api/app/Http/Controllers/Api/V1/DestinationController.php`
- `api/app/Http/Requests/DestinationIndexRequest.php`
- `api/app/Http/Resources/DestinationListResource.php`
- `api/app/Http/Resources/DestinationDetailResource.php`
- `api/database/seeders/DestinationCatalogSeeder.php`
- `api/tests/Feature/DestinationCatalogTest.php`
- `mobile/lib/features/catalog/domain/entities/destination.dart`
- `mobile/lib/features/catalog/domain/repositories/catalog_repository.dart`
- `mobile/lib/features/catalog/domain/usecases/list_destinations.dart`
- `mobile/lib/features/catalog/domain/usecases/get_destination.dart`
- `mobile/lib/features/catalog/data/datasources/catalog_remote_data_source.dart`
- `mobile/lib/features/catalog/data/datasources/catalog_local_data_source.dart`
- `mobile/lib/features/catalog/data/repositories/catalog_repository_impl.dart`
- `mobile/lib/features/catalog/presentation/cubit/catalog_list_cubit.dart`
- `mobile/lib/features/catalog/presentation/cubit/catalog_list_state.dart`
- `mobile/lib/features/catalog/presentation/bloc/destination_detail_bloc.dart`
- `mobile/lib/features/catalog/presentation/bloc/destination_detail_event.dart`
- `mobile/lib/features/catalog/presentation/bloc/destination_detail_state.dart`
- `mobile/lib/features/catalog/presentation/pages/catalog_list_page.dart`
- `mobile/lib/features/catalog/presentation/pages/destination_detail_page.dart`
- `mobile/test/features/catalog/catalog_repository_test.dart`
- `mobile/test/features/catalog/catalog_list_cubit_test.dart`
- `mobile/test/features/catalog/destination_detail_bloc_test.dart`
- `mobile/test/features/catalog/catalog_pages_test.dart`

Modify:

- `api/routes/api.php`
- `api/bootstrap/app.php`
- `api/database/seeders/DatabaseSeeder.php`
- `api/tests/Feature/FoundationMigrationTest.php`
- `mobile/lib/core/network/api_client.dart`
- `mobile/lib/core/error/exception_mapper.dart`
- `mobile/lib/core/di/injection.dart`
- `mobile/lib/core/router/app_router.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/lib/l10n/app_localizations.dart` (generated)
- `mobile/lib/l10n/app_localizations_en.dart` (generated)
- `mobile/test/features/auth/auth_pages_test.dart`
- `mobile/test/core/api_client_test.dart`

Delete:

- `mobile/lib/features/auth/presentation/pages/placeholder_home_page.dart`

---

### Task 1: Catalog schema migration

**Files:**
- Create: `api/database/migrations/2026_12_27_000005_create_destination_catalog_tables.php`
- Modify: `api/tests/Feature/FoundationMigrationTest.php`

**Interfaces:**
- Consumes: `users` table from foundation
- Produces: `destinations`, `destination_aliases`, `destination_trails`, `destination_trail_status_events`

- [ ] **Step 1: Write the failing test**

Add to `api/tests/Feature/FoundationMigrationTest.php`:

```php
    public function test_destination_catalog_read_tables_exist(): void
    {
        $this->assertTrue(Schema::hasTable('destinations'));
        $this->assertTrue(Schema::hasTable('destination_aliases'));
        $this->assertTrue(Schema::hasTable('destination_trails'));
        $this->assertTrue(Schema::hasTable('destination_trail_status_events'));
        $this->assertTrue(Schema::hasColumn('destinations', 'curated_fields'));
        $this->assertTrue(Schema::hasColumn('destination_trails', 'is_main'));
        $this->assertTrue(Schema::hasColumn('destination_trails', 'fees_text'));
        $this->assertFalse(Schema::hasTable('destination_closure_reports'));
        $this->assertFalse(Schema::hasTable('destination_import_runs'));
    }
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd api && php artisan test --filter=test_destination_catalog_read_tables_exist`
Expected: FAIL — catalog tables missing

- [ ] **Step 3: Write the migration**

Create `api/database/migrations/2026_12_27_000005_create_destination_catalog_tables.php`. Set `public $withinTransaction = false`. In `up()`, run `DB::unprepared` with the destinations, aliases, trails, and status-event DDL from `database/schema/01-destination-catalog.sql` (tables, alters, indexes, checks). Do not create `destination_import_runs`, `destination_import_links`, or `destination_closure_reports`. `down()` drops the four tables in reverse dependency order.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd api && php artisan test --filter=FoundationMigrationTest`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 2: Models, public status, and seeder

**Files:**
- Create: `api/app/Models/Destination.php`
- Create: `api/app/Models/DestinationTrail.php`
- Create: `api/app/Support/PublicAccessStatus.php`
- Create: `api/database/seeders/DestinationCatalogSeeder.php`
- Modify: `api/database/seeders/DatabaseSeeder.php`
- Test: `api/tests/Feature/DestinationCatalogTest.php`

**Interfaces:**
- Produces:
  - `PublicAccessStatus::from(?string $status, mixed $checkedAt): string` returns `unknown` when `$checkedAt` is null or older than 90 days, otherwise `$status` or `unknown`
  - `DestinationCatalogSeeder` inserts the six fixtures, idempotent on `slug`

- [ ] **Step 1: Write the failing tests**

Create `api/tests/Feature/DestinationCatalogTest.php`:

```php
<?php

namespace Tests\Feature;

use App\Support\PublicAccessStatus;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class DestinationCatalogTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_status_is_unknown_when_stale_or_missing(): void
    {
        $this->assertSame('unknown', PublicAccessStatus::from('open', null));
        $this->assertSame('unknown', PublicAccessStatus::from('open', now()->subDays(91)));
        $this->assertSame('open', PublicAccessStatus::from('open', now()->subDays(2)));
        $this->assertSame('closed', PublicAccessStatus::from('closed', now()));
    }

    public function test_seeder_is_idempotent_on_slug(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $this->seed(DestinationCatalogSeeder::class);

        $this->assertSame(6, DB::table('destinations')->where('status', 'verified')->count());
        $this->assertSame(6, DB::table('destination_trails')->where('is_main', true)->count());
        $this->assertTrue(DB::table('destinations')->where('slug', 'mount-pulag')->exists());
        $this->assertTrue(DB::table('destinations')->where('slug', 'mines-view-park')->exists());
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd api && php artisan test --filter=DestinationCatalogTest`
Expected: FAIL — classes not found

- [ ] **Step 3: Implement models, helper, and seeder**

`PublicAccessStatus::from`:

```php
public static function from(?string $status, mixed $checkedAt): string
{
    if ($checkedAt === null || $checkedAt === '') {
        return 'unknown';
    }
    $at = $checkedAt instanceof \DateTimeInterface
        ? \Carbon\Carbon::parse($checkedAt)
        : \Carbon\Carbon::parse((string) $checkedAt);
    if ($at->lt(now()->subDays(90))) {
        return 'unknown';
    }

    return in_array($status, ['open', 'closed', 'unknown'], true) ? $status : 'unknown';
}
```

`Destination` uses `HasUuids`, fillable catalog columns, `mainTrail()` hasOne where `is_main`. `DestinationTrail` belongsTo destination.

Seeder inserts these verified curated rows with one main trail and one status event each. Use `updateOrInsert` on `slug`. Coordinates are claim points, not user GPS:

| slug | name | category | difficulty | region | lat | lng | elevation | status case |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| mount-pulag | Mount Pulag | peak | major | CAR | 16.596 | 120.899 | 2922 | open, checked now |
| mount-apo | Mount Apo | peak | technical | Region XI | 6.987 | 125.271 | 2954 | open, checked now |
| mount-batulao | Mount Batulao | peak | minor | Region IV-A | 14.045 | 120.811 | 811 | closed, checked now |
| mount-pinatubo | Mount Pinatubo | peak | major | Region III | 15.142 | 120.350 | 1486 | open stored, checked 91 days ago |
| mount-daraitan | Mount Daraitan | peak | minor | Region IV-A | 14.598 | 121.403 | 739 | open; registration, guide, fees null |
| mines-view-park | Mines View Park | viewpoint | minor | CAR | 16.423 | 120.627 | 1500 | open, checked now |

Insert geography with `ST_GeogFromText('SRID=4326;POINT(lng lat)')`. Destination `difficulty` matches the main trail. Call the seeder from `DatabaseSeeder`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd api && php artisan test --filter=DestinationCatalogTest`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 3: Public list endpoint

**Files:**
- Create: `api/app/Http/Requests/DestinationIndexRequest.php`
- Create: `api/app/Http/Resources/DestinationListResource.php`
- Create: `api/app/Http/Controllers/Api/V1/DestinationController.php`
- Modify: `api/routes/api.php`
- Test: `api/tests/Feature/DestinationCatalogTest.php`

**Interfaces:**
- Consumes: Task 1 tables, Task 2 seeder and `PublicAccessStatus`
- Produces: `GET /api/v1/destinations` as specified

- [ ] **Step 1: Write the failing tests**

Add to `DestinationCatalogTest`:

```php
    public function test_public_list_returns_only_verified_destinations(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        DB::table('destinations')->where('slug', 'mount-pulag')->update(['status' => 'seeded']);

        $this->getJson('/api/v1/destinations')
            ->assertOk()
            ->assertJsonMissing(['slug' => 'mount-pulag'])
            ->assertJsonPath('data.0.name', 'Mines View Park');
    }

    public function test_category_and_difficulty_filters_compose(): void
    {
        $this->seed(DestinationCatalogSeeder::class);

        $this->getJson('/api/v1/destinations?category=viewpoint&difficulty=minor')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'mines-view-park');
    }

    public function test_invalid_filters_return_422(): void
    {
        $this->getJson('/api/v1/destinations?category=volcano')
            ->assertStatus(422)
            ->assertJsonPath('code', 'validation');
    }

    public function test_stale_checked_at_returns_unknown_status(): void
    {
        $this->seed(DestinationCatalogSeeder::class);

        $row = collect($this->getJson('/api/v1/destinations')->json('data'))
            ->firstWhere('slug', 'mount-pinatubo');
        $this->assertSame('unknown', $row['access_status']);
    }

    public function test_list_omits_internal_fields_and_paginates(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        for ($i = 0; $i < 16; $i++) {
            $this->insertVerifiedPeak('peak-'.$i, 'Peak '.$i);
        }

        $first = $this->getJson('/api/v1/destinations')->assertOk();
        $first->assertJsonCount(20, 'data');
        $this->assertNotNull($first->json('meta.next_cursor'));
        $this->assertArrayNotHasKey('source_ref', $first->json('data.0'));
        $this->assertArrayNotHasKey('curated_fields', $first->json('data.0'));

        $second = $this->getJson('/api/v1/destinations?cursor='.$first->json('meta.next_cursor'))
            ->assertOk();
        $this->assertNotEmpty($second->json('data'));
        $this->assertNull($second->json('meta.next_cursor'));
    }
```

Add a private `insertVerifiedPeak(string $slug, string $name)` helper that inserts a verified peak plus main trail so pagination has more than 20 rows.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd api && php artisan test --filter=DestinationCatalogTest`
Expected: FAIL — route missing

- [ ] **Step 3: Implement list**

`DestinationIndexRequest` rules:

```php
return [
    'category' => ['sometimes', 'in:peak,trail,camp,viewpoint,waterfall,landmark'],
    'difficulty' => ['sometimes', 'in:minor,major,technical'],
    'cursor' => ['sometimes', 'string'],
    'bounds' => ['sometimes'],
];
```

Ignore `bounds`. Decode cursor as base64 JSON `{name,id}`. Query verified, `deleted_at` null, optional filters, order `name`,`id`, limit 21. If 21 rows, `next_cursor` is the 20th row. Select display fields only. Map lat/lng with `ST_Y(location::geometry)` and `ST_X(location::geometry)`. `access_status` uses `PublicAccessStatus::from` on the main trail.

`DestinationListResource` returns `id`, `name`, `slug`, `category`, `difficulty`, `region`, `elevation_m`, `latitude`, `longitude`, `access_status`, `access_status_checked_at`.

Register `Route::get('/destinations', [DestinationController::class, 'index']);` with no auth middleware. Return `CursorPage::make(...)`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd api && php artisan test --filter=DestinationCatalogTest`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 4: Public detail endpoint and not_found

**Files:**
- Create: `api/app/Http/Resources/DestinationDetailResource.php`
- Modify: `api/app/Http/Controllers/Api/V1/DestinationController.php`
- Modify: `api/routes/api.php`
- Modify: `api/bootstrap/app.php`
- Test: `api/tests/Feature/DestinationCatalogTest.php`

**Interfaces:**
- Produces: `GET /api/v1/destinations/{destination}`; API 404 `{ "code": "not_found", ... }`

- [ ] **Step 1: Write the failing tests**

```php
    public function test_detail_returns_trail_fields_and_null_unknowns(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $id = DB::table('destinations')->where('slug', 'mount-daraitan')->value('id');

        $this->getJson('/api/v1/destinations/'.$id)
            ->assertOk()
            ->assertJsonPath('data.slug', 'mount-daraitan')
            ->assertJsonPath('data.trail.registration_required', null)
            ->assertJsonPath('data.trail.guide_required', null)
            ->assertJsonPath('data.trail.fees_text', null)
            ->assertJsonMissingPath('data.source_ref')
            ->assertJsonMissingPath('data.curated_fields');
    }

    public function test_unverified_or_unknown_detail_is_not_found(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $id = DB::table('destinations')->where('slug', 'mount-pulag')->value('id');
        DB::table('destinations')->where('id', $id)->update(['status' => 'archived']);

        $this->getJson('/api/v1/destinations/'.$id)
            ->assertNotFound()
            ->assertJsonPath('code', 'not_found');
        $this->getJson('/api/v1/destinations/00000000-0000-0000-0000-000000000000')
            ->assertNotFound()
            ->assertJsonPath('code', 'not_found');
    }
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd api && php artisan test --filter=test_detail_returns_trail_fields_and_null_unknowns`
Expected: FAIL — route missing

- [ ] **Step 3: Implement detail and 404 mapping**

`show(string $destination)` loads a verified, not-deleted row with main trail. Missing row: `abort(404)`.

`DestinationDetailResource` adds `province`, `municipality`, `estimated_duration_minutes`, `jump_off_name`, `claim_radius_m`, and `trail` with `id`, `name`, `difficulty`, public `access_status`, `access_status_source_url`, `access_status_checked_at`, `registration_required`, `registration_note`, `guide_required`, `fees_text`.

In `api/bootstrap/app.php`, map status 404 to code `not_found`:

```php
$code = match ($status) {
    401 => 'unauthenticated',
    403 => 'forbidden',
    404 => 'not_found',
    422 => 'validation',
    429 => 'rate_limited',
    default => 'server_error',
};
```

Register `Route::get('/destinations/{destination}', [DestinationController::class, 'show']);`

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd api && php artisan test --filter=DestinationCatalogTest`
Expected: PASS

Run: `cd api && php artisan test`
Expected: all Laravel tests PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 5: Flutter HTTP mapping for catalog reads

**Files:**
- Modify: `mobile/lib/core/network/api_client.dart`
- Modify: `mobile/lib/core/error/exception_mapper.dart`
- Modify: `mobile/test/core/api_client_test.dart`

**Interfaces:**
- Produces: `ApiClient.get(String path, {Map<String, String>? query})`; `not_found` failures

- [ ] **Step 1: Write the failing tests**

Add to `mobile/test/core/api_client_test.dart` a GET that records the query string, and a 404 body `{code: not_found, message: Not found, request_id: r1}` that throws `Failure(code: 'not_found')`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/core/api_client_test.dart`
Expected: FAIL — `query` not defined / `not_found` mapped to `server_error`

- [ ] **Step 3: Implement mapping**

Change `get` to:

```dart
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) {
    final uriPath = query == null || query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
    return _send('GET', uriPath);
  }
```

If `path` already includes the host, keep using `Uri.parse('$baseUrl$path')` after appending query with `Uri.parse('$baseUrl$path').replace(queryParameters: query)`.

Add `'not_found'` to `_allowedCodes`. Map HTTP 404 to `not_found` in `_codeForStatus`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/core/api_client_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 6: Catalog repository and Drift cache

**Files:**
- Create: catalog domain entities, repository, use cases, remote/local data sources, repository impl
- Create: `mobile/test/features/catalog/catalog_repository_test.dart`
- Modify: `mobile/lib/core/di/injection.dart`

**Interfaces:**
- Produces:
  - `Destination` with list fields plus optional detail/`trail`
  - `CatalogRepository.watchList({String? category, String? difficulty})` → `Stream<CatalogListResult>`
  - `CatalogRepository.watchDetail(String id)` → `Stream<Destination>`
  - `CatalogListResult({required List<Destination> items, required bool fromCache, String? nextCursor})`

- [ ] **Step 1: Write the failing repository tests**

Use `AppDatabase.memory()` and `MockClient`. Cover:

- list emits cache first, then remote, and writes `cached_destinations`
- list offline with cache returns cached rows
- list offline with empty cache throws `Failure(code: 'offline')`
- list filters cached rows by category and difficulty when offline
- detail emits cached payload first, then remote
- detail 404 throws `Failure(code: 'not_found')`

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_repository_test.dart`
Expected: FAIL — catalog files missing

- [ ] **Step 3: Implement the data layer**

Remote:

```dart
Future<Map<String, dynamic>> list({
  String? category,
  String? difficulty,
  String? cursor,
}) {
  return _call(() => _api.get('/api/v1/destinations', query: {
    if (category != null) 'category': category,
    if (difficulty != null) 'difficulty': difficulty,
    if (cursor != null) 'cursor': cursor,
  }));
}

Future<Map<String, dynamic>> show(String id) {
  return _call(() => _api.get('/api/v1/destinations/$id'));
}
```

Wrap every call in try/catch like `AuthRemoteDataSource`.

Local source reads/writes `cachedDestinations`. Store list columns plus `payload` JSON of the full destination map. `fetchedAt` is UTC ISO-8601.

Repository `watchList`:

1. Read cached rows, apply category/difficulty filters, yield `fromCache: true` when any cached row exists
2. Fetch remote page 1 with the same filters
3. Upsert returned rows
4. Yield remote items `fromCache: false`
5. On remote failure, keep cache if step 1 yielded; otherwise rethrow the `Failure`

`watchDetail` follows the same cache-then-network pattern using the row payload. Do not write the outbox.

Register remote, local, repository, `ListDestinations`, and `GetDestination` in GetIt.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_repository_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 7: List Cubit and detail Bloc

**Files:**
- Create: list Cubit/state, detail Bloc/event/state
- Create: `mobile/test/features/catalog/catalog_list_cubit_test.dart`
- Create: `mobile/test/features/catalog/destination_detail_bloc_test.dart`
- Modify: `mobile/lib/core/di/injection.dart`

**Interfaces:**
- Produces:
  - `CatalogListCubit.load()`, `setCategory(String?)`, `setDifficulty(String?)`, `loadMore()`, `refresh()`
  - `DestinationDetailBloc` with `DestinationDetailRequested(id)`
  - States expose loading, items, empty, failure, fromCache, nextCursor

- [ ] **Step 1: Write the failing Cubit and Bloc tests**

Cubit: first load emits cached items then remote items; filter change reloads; offline with no cache emits failure; empty remote list emits empty.

Bloc: requested id emits cached destination then remote; `not_found` emits not-found failure; offline with cache keeps the destination.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_list_cubit_test.dart test/features/catalog/destination_detail_bloc_test.dart`
Expected: FAIL — Cubit/Bloc missing

- [ ] **Step 3: Implement Cubit and Bloc**

Keep UI out of these classes. Map stream results into immutable state. Register `CatalogListCubit` as a factory and `DestinationDetailBloc` as a factory.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_list_cubit_test.dart test/features/catalog/destination_detail_bloc_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 8: Catalog pages, localization, and routing

**Files:**
- Create: `catalog_list_page.dart`, `destination_detail_page.dart`, `catalog_pages_test.dart`
- Modify: `app_en.arb`, generated l10n, `app_router.dart`, `injection.dart`, `auth_pages_test.dart`
- Delete: `placeholder_home_page.dart`

**Interfaces:**
- Consumes: Task 7 Cubit/Bloc, Auth Bloc sign-out and sync retry
- Produces: signed-in `/` catalog list; `/destinations/{id}` detail

- [ ] **Step 1: Write the failing widget tests**

Create `catalog_pages_test.dart` and update auth page tests that currently expect `Foundation ready`:

- signed-in launch shows catalog list, not `Foundation ready`
- Sign out is in the app bar and returns to the auth gate
- Retry appears only when `syncPending` is true
- tapping a row opens detail
- Daraitan detail shows `unknown` for missing fees/guide/registration
- Pinatubo shows `unknown` status

Auth tests that open home after login or restore should expect the catalog title instead of `Foundation ready`. Keep Sign out assertions, now on the app bar.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart test/features/auth/auth_pages_test.dart`
Expected: FAIL — still shows Foundation ready / catalog pages missing

- [ ] **Step 3: Implement pages and routing**

Add arb keys: `catalogTitle` `Catalog`, `catalogEmpty` `No destinations`, `unknownValue` `unknown`, `destinationNotFound` `Destination not found.`, `category`, `difficulty`, `registration`, `guide`, `fees`, `accessStatus`, `lastChecked`, `allCategories`, `allDifficulties`.

List page: `AppBar` title Catalog, Sign out action, Retry action when `AuthBloc.state.syncPending`. Two plain `DropdownButton`s for category and difficulty, including All. `RefreshIndicator` + `ListView`. Loading, empty, error, cached states.

Detail page: back `AppBar`, fields from the spec. Null trail booleans/fees render `l10n.unknownValue`.

Router: authenticated `_LaunchGate` returns `CatalogListPage`. Add `/destinations/` prefix route that reads the id. Provide Cubit/Bloc from GetIt.

Delete `PlaceholderHomePage` and its import.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter gen-l10n && flutter test test/features/catalog/catalog_pages_test.dart test/features/auth/auth_pages_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

Do not commit unless the user asks.

---

### Task 9: Full suite and launch check

**Files:**
- Modify: any remaining tests that still expect placeholder home

- [ ] **Step 1: Run Laravel tests**

Run: `cd api && php artisan test`
Expected: PASS

- [ ] **Step 2: Run Flutter tests and analyze**

Run: `cd mobile && flutter test`
Expected: PASS

Run: `cd mobile && flutter analyze`
Expected: no issues

- [ ] **Step 3: Verify on a running app if one is connected**

Hot restart. Sign in. Confirm catalog list, filters, detail `unknown` values, Sign out, and offline reopen after one successful load.

Do not mark Destination catalog Done. Do not commit unless asked.
