# Track Records Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship the Track Records vertical slice: Laravel check-in verification/scoring + admin review API, and an offline-first Flutter feature (manual + GPS queue, history/stats) with plain domain UI.

**Architecture:** Laravel: one migration (`user_checkins`, `checkin_gps_evidence`, canonical `leaderboard_periods` + `point_events` per `database/schema/04-leaderboards.sql`, `users.is_admin`), Eloquent models, a single `TrackRecordService` owning all verification/scoring/review transitions in DB transactions, thin controllers. Flutter (feature-first Clean Architecture): `track_records` domain entities + `LocationService` stub interface, data layer reusing existing `CachedCheckins`/`OutboxStore`/`GpsQueue`/`SyncCoordinator`, `CheckInBloc` + `TrackRecordsCubit`, two plain pages wired in `AppRouter`, DI in `injection.dart`, strings in `app_en.arb`.

**Tech Stack:** Laravel/PHPUnit (pgsql+PostGIS test DB), Flutter/`flutter_bloc`/Drift/GetIt, `material_ui`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-30-track-records-design.md` (approved). Domain first; gamified design pass later.
- Verification order (GPS): mock → accuracy>50 → outside radius → dwell/2-fix → late>7d review → time-discrepancy review → device_compromised review → verified. Points minor 100 / major 200 / technical 300; 0 if closed on climb date or monthly repeat; award + `point_events` row in same transaction.
- Idempotent on `(user_id, idempotency_key)`; manual never scores and never creates point events.
- Public/`/me` responses never expose raw GPS latitude/longitude.
- Every HTTP call in Flutter wrapped in `try/catch`; `Failure` rethrown, others mapped (existing `CatalogRemoteDataSource` pattern).
- No taglines/helper text in UI; all strings from `app_en.arb`; tokens only (`TaragColors`), no new colors.
- Deviation from spec's simplified `point_events`: follow canonical `04-leaderboards.sql` (`leaderboard_periods` get-or-create by month, `award_month` date, `event_type='award'`, unique `(user_id,destination_id,award_month)`), so the Leaderboards slice reuses it. `users.is_admin` boolean added by this slice's migration (no admin column exists today).

---

### Task 1: Laravel schema + models

**Files:**
- Create: `api/database/migrations/2026_12_30_000006_create_track_records_tables.php`
- Create: `api/app/Models/UserCheckin.php`, `api/app/Models/CheckinGpsEvidence.php`, `api/app/Models/PointEvent.php`, `api/app/Models/LeaderboardPeriod.php`
- Modify: `api/app/Models/User.php` (`is_admin` cast)
- Test: `api/tests/Feature/TrackRecordsTest.php` (created in Task 3)

**Interfaces:**
- Produces: tables `user_checkins` (unique `user_id+idempotency_key`), `checkin_gps_evidence` (`checkin_id` PK, `latitude`/`longitude` doubles, `accuracy_m`, `captured_at`, `device_at`, `uploaded_at`, flag columns, `expires_at`), `leaderboard_periods` (unique `kind+starts_at`), `point_events` (unique `checkin_id+period_id` and `user_id+destination_id+award_month` where award); models with relations `UserCheckin::destination/trail/evidence/pointEvent`, `User::checkins()`.

- [ ] **Step 1:** Migration via `Schema::create` (+ `Schema::table('users')` add `is_admin`), `withinTransaction=false` not needed (no PostGIS DDL). Guard with `hasTable`/`hasColumn` for re-runs.
- [ ] **Step 2:** Models: `HasUuids`, fillable, casts (datetimes, booleans, `distance_m` float, `awarded_points` int). `User` cast `'is_admin' => 'boolean'`.
- [ ] **Step 3:** Run `php artisan migrate --database=pgsql` against test DB config via phpunit later (Task 3); commit.

### Task 2: Laravel `TrackRecordService` + controllers + routes

**Files:**
- Create: `api/app/Services/TrackRecordService.php`
- Create: `api/app/Http/Controllers/Api/V1/CheckInController.php`, `api/app/Http/Controllers/Api/V1/AdminCheckInController.php`, `api/app/Http/Controllers/Api/V1/MyCheckInsController.php`
- Modify: `api/routes/api.php`
- Test: `api/tests/Feature/TrackRecordsTest.php`

**Interfaces:**
- Consumes: Task 1 models; destination lookup `Destination::where('status','verified')` with `mainTrail`.
- Produces:
  - `TrackRecordService::logManual(User $user, array $data): UserCheckin`
  - `TrackRecordService::submitGps(User $user, array $data): UserCheckin`
  - `TrackRecordService::approve(User $admin, UserCheckin $checkin): UserCheckin` / `::reject(User $admin, UserCheckin $checkin, string $reason): UserCheckin`
  - `TrackRecordService::stats(User $user): array{verified_count,manual_count,current_month_points,total_points}`
  - Routes: `POST /check-ins/manual`, `POST /check-ins/gps`, `GET /me/check-ins`, `GET /me/stats`, `POST /admin/check-ins/{checkIn}/approve|reject` — all `auth:sanctum` + `EnsureAccountIsActive` (admin additionally checks `is_admin` → 403).
  - Check-in JSON (single shape for all responses): `id, destination_id, trail_id, method, verification_status, logged_at, verified_at, uploaded_at, distance_m, claim_radius_m, awarded_points, rejection_code, review_reason` — never lat/lng.

- [ ] **Step 1:** Write failing `TrackRecordsTest` (Task 3 steps) first for manual + verified GPS happy paths.
- [ ] **Step 2:** Service: `DB::transaction`; idempotency via `UserCheckin::firstOrCreate` on `(user_id, idempotency_key)` — on existing, return it untouched. Distance: `DB::selectOne("SELECT ST_Distance(location::geography, ST_SetSRID(ST_MakePoint(?,?),4326)::geography) AS d FROM destinations WHERE id = ?")` (lng, lat order in MakePoint).
- [ ] **Step 3:** Trail status on climb date: latest `destination_trail_status_events` where `effective_from <= logged_date AND (effective_to IS NULL OR effective_to >= logged_date)`; fallback main trail `access_status` only if `access_status_checked_at` within 90 days (reuse `PublicAccessStatus::from`), else `unknown`.
- [ ] **Step 4:** Scoring helper `awardIfEligible($checkin, $scoringMonth)`: skip if closed/repeat; repeat = existing `point_events` award for `(user, destination, award_month)`; get-or-create `LeaderboardPeriod` (kind `month`, starts_at month-start, ends_at +1 month); create `PointEvent` (event_type `award`). Used by both GPS submit and admin approve (approve scoring month = climb month; "board finalized" does not exist yet, so climb month always — ponytail: add finalization check when Leaderboards slice lands).
- [ ] **Step 5:** Controllers validate with `$request->validate(...)` (GPS: `destination_id` uuid exists verified, lat -90..90, lng -180..180, accuracy 0..100, `gps_fix_at`/`device_at` dates, `fix_count>=1`, `dwell_seconds>=0`, booleans). Admin approve/reject abort 403 when `!$user->is_admin`. MyCheckIns: paginate by `logged_at desc, id desc` (limit 50, no cursor needed for slice), stats from service.
- [ ] **Step 6:** Run `php artisan test --filter=TrackRecordsTest` — see Task 3.

### Task 3: Laravel tests

**Files:**
- Create: `api/tests/Feature/TrackRecordsTest.php`

**Interfaces:**
- Consumes: Task 2 routes/service; `DestinationCatalogSeeder`; `User::factory()` + `Sanctum::actingAs($user)`.
- Produces: passing tests for: manual zero points/no point-event; GPS verified at summit (200 for major Pulag) + point event; distance inside (~50 m) vs outside (~150 m); accuracy 51 rejected; mock rejected; fix_count=1+dwell 0 rejected, fix_count=1+dwell=120 verified; 15m vs 15m+1s discrepancy; future clock +3min review; 8-day late review; device_compromised review; idempotent replay (same id, 1 check-in, 1 event); monthly repeat 0 pts (second verified same month) then scores again next month (`logged_at` next month); closed trail 0 pts; admin approve awards points + reject sets reason; non-admin 403; `/me/check-ins` + `/me/stats` shapes, response has no `latitude`/`longitude` keys anywhere.

- [ ] **Step 1:** Write tests (helper: `destinationLatLng('mount-pulag')` via `ST_Y/ST_X`, `gpsPayload($overrides)` with `now()`-relative times, idempotency uuid, `fix_count=2`, `dwell_seconds=120`).
- [ ] **Step 2:** Run `php artisan test --filter=TrackRecordsTest` (requires local pgsql `tarag_test` + PostGIS, as existing suite). Expected PASS. Commit Tasks 1–3 together if green.

### Task 4: Flutter domain + data (`track_records`)

**Files:**
- Create: `mobile/lib/features/track_records/domain/entities/track_record.dart`
- Create: `mobile/lib/features/track_records/domain/services/location_service.dart`
- Create: `mobile/lib/features/track_records/domain/repositories/track_records_repository.dart`
- Create: `mobile/lib/features/track_records/domain/usecases/track_record_usecases.dart`
- Create: `mobile/lib/features/track_records/data/datasources/track_records_remote_data_source.dart`
- Create: `mobile/lib/features/track_records/data/datasources/track_records_local_data_source.dart`
- Create: `mobile/lib/features/track_records/data/repositories/track_records_repository_impl.dart`
- Modify: `mobile/lib/core/di/injection.dart`, `mobile/lib/l10n/app_en.arb` (+ generated localizations)
- Test: `mobile/test/features/track_records/track_records_repository_test.dart`, `mobile/test/features/track_records/check_in_bloc_test.dart`

**Interfaces:**
- Consumes: `ApiClient`, `AppDatabase` (`CachedCheckins`, `OutboxStore`, `GpsQueue`), `ConnectivityMonitor`, `Failure`.
- Produces:
  - `TrackRecord{id, destinationId, method, verificationStatus, loggedAt, awardedPoints, distanceM?, rejectionCode?, reviewReason?, uploadState}` + `fromJson`; `TrackRecordStats{verifiedCount, manualCount, currentMonthPoints, totalPoints}`; `GpsReading{latitude, longitude, accuracyM, gpsFixAt, deviceAt, isMock, deviceCompromised, fixCount, dwellSeconds}`.
  - `abstract class LocationService { Future<bool> hasPermission(); Future<GpsReading?> capture(); }` + `StubLocationService` (permission `false`, capture `null`) registered in DI.
  - `TrackRecordsRepository`: `Future<TrackRecord> logManual({required String destinationId, required String idempotencyKey, required DateTime loggedAt})`, `Future<TrackRecord> submitGps({required GpsReading reading, required String destinationId, required String idempotencyKey, required DateTime loggedAt})`, `Future<List<TrackRecord>> listRecords()`, `Future<TrackRecordStats> stats()`.
  - Use cases: `LogManualVisit`, `SubmitGpsCheckIn`, `ListTrackRecords`, `GetTrackRecordStats` (thin call wrappers).
  - Remote DS: `createManual(payload)`, `createGps(payload)`, `listMine()`, `stats()` — each `try/on Failure rethrow/catch → Failure(server_error)`.
  - Local DS: `upsertPending(record)`, `upsertSynced(recordJson)`, `listAll()` (loggedAt desc), `markSynced(idempotencyKey, recordJson)`.
  - Impl manual: write local pending (`id=idempotencyKey`, payload json, `uploadState=pending_upload`, `synchronized=0`) + `OutboxStore.enqueue(feature:'track_records', operation:'manual_check_in', payload:{destination_id, logged_at, idempotency_key})`; then try remote create → `upsertSynced` + `outbox.markSynced`; on offline/timeout Failure return local pending record; other Failures rethrow.
  - Impl GPS: try remote create → cache synced, return. On offline/timeout: `GpsQueue.enqueue(GpsCapture(...))` + local pending, return pending record.
  - Impl list/stats: fetch remote in try/catch; upsert all into cache; on offline/timeout serve cache. Stats fallback computed from cached records when remote unreachable.
  - DI: register `LocationService` (stub), both DS, `TrackRecordsRepository`, 4 use cases; wire `OutboxProcessor.send` to handle `track_records/manual_check_in` entries (remote create + local `upsertSynced`); wire `SyncCoordinator(uploadGps:)` to remote GPS create + local `upsertSynced` (coordinator already removes queue entry on success, keeps on throw).

- [ ] **Step 1:** Add l10n keys (`trackRecords`, `logClimb`, `manualVisit`, `gpsCheckIn`, `pendingUpload`, `needsReview`, `rejected`, `notVerified`, `savedManual`, `permissionDenied`, `noRecords`, `totalPoints`, `thisMonth`, `captureGps`); points rendered as `'$points pts'` in UI code (no key needed). Run `flutter gen-l10n`.
- [ ] **Step 2:** Write repository tests w/ `AppDatabase.memory()` + `ApiClient(MockClient)` + fake `ConnectivityMonitor`: manual online syncs+marks synced; manual offline returns pending + outbox entry, then `SyncCoordinator.refresh()`-style processor send marks synced; GPS offline enqueues `GpsQueue` + pending cache, reconnect upload clears queue; list serves cache offline.
- [ ] **Step 3:** Implement domain/data/DI; run repository tests PASS.

### Task 5: Flutter presentation + routes

**Files:**
- Create: `mobile/lib/features/track_records/presentation/bloc/check_in_bloc.dart` (+ event/state in same folder)
- Create: `mobile/lib/features/track_records/presentation/cubit/track_records_cubit.dart` (+ state)
- Create: `mobile/lib/features/track_records/presentation/pages/check_in_page.dart`
- Create: `mobile/lib/features/track_records/presentation/pages/track_records_page.dart`
- Modify: `mobile/lib/core/router/app_router.dart`, `mobile/lib/features/catalog/presentation/pages/catalog_list_page.dart` (AppBar `Track Records` action), `mobile/lib/features/catalog/presentation/pages/destination_detail_page.dart` (`Log climb` button)
- Test: `mobile/test/features/track_records/track_records_pages_test.dart`, extend `check_in_bloc_test.dart`

**Interfaces:**
- Consumes: Task 4 use cases + `LocationService`.
- Produces:
  - `CheckInBloc(LocationService, LogManualVisit, SubmitGpsCheckIn)`; events `CheckInManualRequested(destinationId)`, `CheckInGpsRequested(destinationId)`; states via sealed-ish single state class: `status` enum {initial, capturing, submitting, pendingUpload, verified, needsReview, rejected, manualSaved, permissionDenied, error}, `record?`, `failure?`. GPS flow: permission → capture (null → error) → submit → map record.`verificationStatus`/`uploadState` to status.
  - `TrackRecordsCubit(ListTrackRecords, GetTrackRecordStats)`: `load()` emits loading/records/stats/offline flag/failure.
  - Routes: `AppRouter.trackRecords = '/track-records'`; `AppRouter.checkIn(id) = '/destinations/$id/check-in'` matched **before** generic destination-detail prefix.
  - `CheckInPage`: AppBar title destination-scoped (`Log climb`), two buttons (GPS filled, manual outlined), status text only when non-initial (no helper/tagline copy). On terminal states keep user on page (plain slice UI).
  - `TrackRecordsPage`: AppBar `Track Records`, stats (`totalPoints`, `thisMonth`, counts as plain rows), record list rows: status label + points + date (no coordinates), empty state `noRecords`, offline banner reusing `l10n.offline`.
  - Entry points as above; detail `Log climb` placed under metadata card, catalog AppBar gets text action before Sign out.

- [ ] **Step 1:** Bloc tests: fake `LocationService` (denied → permissionDenied; reading → verified), fake repository returns pending → pendingUpload, rejected record → rejected.
- [ ] **Step 2:** Implement bloc/cubit/pages/router/entry points.
- [ ] **Step 3:** Widget tests: pump app signed-in via `configureDependencies(MockClient)` (mirror catalog tests), tap `Log climb` → manual tap → saved/pending text; `Track Records` page shows seeded cached record + stats. Run PASS.

### Task 6: Verify + commit

- [ ] **Step 1:** `cd api && php artisan test` (full suite green).
- [ ] **Step 2:** `cd mobile && flutter analyze && flutter test` (full suite green).
- [ ] **Step 3:** Hot restart running emulator app via DTD (`hot_restart`, then `get_runtime_errors` expect none).
- [ ] **Step 4:** Commit per task (Laravel slice, Flutter data, Flutter UI) with messages matching prior style.
