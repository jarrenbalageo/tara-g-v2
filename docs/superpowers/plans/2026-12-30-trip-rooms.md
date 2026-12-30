# Trip Rooms Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Hosts schedule destination climbs with hashed expiring invites, capacity-safe joins, add-ons, attendance, reports, and blocks; Flutter list/detail/join/create flows with offline stale reads.

**Architecture:** One `TripRoomService` aggregate owns every transition in transactions (like `TrackRecordService`); thin controllers validate and map typed `TripRoomDomainException` codes to JSON. Flutter mirrors `whats_next`: entities → remote/local DS → repository → use cases → cubits → pages, consuming server state only.

**Tech Stack:** Laravel (Postgres/PostGIS migrations, Sanctum), Flutter (flutter_bloc, Drift, get_it, material_ui).

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-30-trip-rooms-design.md` (canonical schema `database/schema/05-trip-rooms.sql`).
- Every HTTP call wrapped in try/catch; typed `Failure` on Flutter, `{code,message}` JSON on Laravel.
- Commits carry NO `Co-authored-by` trailer: commit via plumbing (`write-tree` + `commit-tree` + `update-ref`), verify `%(trailers)` empty.
- Shell for flutter/php/git: `required_permissions: ["all"]`; git writes: `["git_write"]`.
- Design tokens only (`TaragColors`), light+dark; tap targets ≥48; strings in `app_en.arb` sentence case, uppercase in widget.

---

### Task 1: Laravel schema and models

**Files:**
- Create: `api/database/migrations/2026_12_30_000009_create_trip_room_tables.php`
- Create: `api/app/Models/{TripRoom,TripRoomMember,TripRoomAddon,TripRoomMemberAddon,TripRoomReport,TripRoomAttendance}.php`
- Check/create: `api/app/Models/UserBlock.php` (table exists in foundation migration)

**Interfaces:**
- Produces: `TripRoom` (HasUuids, `$hidden=['invite_token_digest']`, `members()`, `addons()`, `host()`, `destination()`, casts `target_at/invite_expires_at/completed_at/cancelled_at` datetime), `TripRoomMember` (`$incrementing=false`, PK composite via `$primaryKey` unset — use managed manually, `user()`, `attendance()`), `TripRoomAddon` (`selections()`, `memberAddons()`), `TripRoomMemberAddon`, `TripRoomReport`, `TripRoomAttendance` (`$timestamps=false` where table has none), `UserBlock` (`blocker_id`, `blocked_id`).

- [ ] **Step 1:** Migration mirrors canonical SQL exactly: 6 tables, checks (`max_slots` 2–100, status enums, `(status='completed')=(completed_at IS NOT NULL)`, reporter≠reported), partial unique single-host index, reports queue index, composite FKs for `trip_room_member_addons` and `trip_room_attendance`, `invite_token_digest` binary unique.
- [ ] **Step 2:** Models per Interfaces; `TripRoomMember` has no surrogate key: set `protected $incrementing = false;` and query by `(room_id,user_id)`.
- [ ] **Step 3:** Run `php artisan migrate --force` in `api/` — expected: migration DONE, no errors.
- [ ] **Step 4:** Commit.

### Task 2: TripRoomService transitions

**Files:**
- Create: `api/app/Services/TripRoomService.php`, `api/app/Exceptions/TripRoomDomainException.php` (`__construct(string $errorCode, string $message, int $status = 409)`)

**Interfaces:**
- Consumes: Task 1 models, `UserCheckin` (attendance link validation), `UserBlock`.
- Produces (all throw `TripRoomDomainException` on rule breaks):
  - `create(User $host, array $data): array{room: TripRoom, token: string}`
  - `update(User $host, TripRoom $room, array $data): TripRoom` (host, `open` only, `max_slots >= joined`)
  - `lock|complete|cancel(User $host, TripRoom $room): TripRoom`
  - `joinByToken(User $user, string $token): TripRoom`
  - `leave(User $user, TripRoom $room): void`
  - `rotateInvite(User $host, TripRoom $room, ?string $expiresAt): string` (raw token)
  - `addAddon(User $host, TripRoom $room, array $data): TripRoomAddon`, `updateAddon(...)`
  - `selectAddon(User $user, TripRoom $room, TripRoomAddon $addon): void`, `deselectAddon(...)`
  - `markAttendance(User $host, TripRoom $room, string $userId, string $status): TripRoomAttendance`
  - `confirmAttendance(User $user, TripRoom $room, ?string $checkinId): TripRoomAttendance`
  - `report(User $reporter, TripRoom $room, string $reportedId, string $reason): TripRoomReport`
  - `block(User $user, string $blockedId): void`, `unblock(User $user, string $blockedId): void`
  - `present(TripRoom $room, ?User $viewer): array` — room + destination summary + host/member/addon/attendance summaries, display name + avatar only. Raw invite token/url appear ONLY in create/rotate responses (added by controllers), never in `present()`.

- [ ] **Step 1:** Token helpers: `$token = Str::random(48); $digest = hash('sha256', $token, true);` store digest; lookup `where('invite_token_digest', $digest)`.
- [ ] **Step 2:** `create`: transaction — room row, host member (`role=host, status=joined`), host attendance (`pending`). Expiry default `now+7d`.
- [ ] **Step 3:** `joinByToken`: `DB::transaction` + `TripRoom::whereKey($id)->lockForUpdate()`; checks in order: digest match (else `invalid_invite` 404), expiry (`invite_expired` 410), status (`room_locked`/`already_completed`/`room_cancelled` 409), block either way (`forbidden` 403), already joined → return room, capacity `joined >= max_slots` → `room_full` 409; upsert member `joined` (clears `left_at`), create attendance `pending` if missing.
- [ ] **Step 4:** Transitions guard current status map; `complete` sets `completed_at`, `cancel` sets `cancelled_at` in same transaction (satisfies CHECKs).
- [ ] **Step 5:** `selectAddon`: lock addon row, count selections vs `capacity` (null = unlimited) → `addon_full`.
- [ ] **Step 6:** `confirmAttendance`: own row only; if `$checkinId`, verify check-in belongs to user and its destination matches room destination, else `forbidden`/`validation` 422. Sets `attended`, `confirmed_at`, `checkin_id`. Never creates `UserCheckin`.
- [ ] **Step 7:** Commit.

### Task 3: Controllers and routes

**Files:**
- Create: `api/app/Http/Controllers/Api/V1/TripRoomController.php`, `.../TripRoomMemberController.php` (members/addons/attendance/report), `.../UserBlockController.php`, `.../AdminTripRoomReportController.php`
- Modify: `api/routes/api.php` (inside existing `auth:sanctum` + `EnsureAccountIsActive` group; declare `POST /trip-rooms/join` before `GET /trip-rooms/{room}`)

**Interfaces:**
- Consumes: Task 2 service signatures.
- Produces: endpoints from spec table. `create`/`rotate` responses include raw `invite_token` + `invite_url` once; all other room responses use `present()` (digest never exposed). Admin report endpoints require `is_admin` (403 `{code:forbidden}` otherwise), `PATCH` sets `reviewed|dismissed` + `reviewed_at/by`.

- [ ] **Step 1:** Controllers: validate (rules in spec/Global Constraints), try/catch `TripRoomDomainException` → `response()->json(['code'=>..., 'message'=>...], $status)`; catch `Throwable` → report + 500 `{code:server_error}`.
- [ ] **Step 2:** Routes per spec table.
- [ ] **Step 3:** Run `php artisan migrate --force`; smoke via tests in Task 4.
- [ ] **Step 4:** Commit.

### Task 4: Laravel tests

**Files:**
- Create: `api/tests/Feature/TripRoomsTest.php`

**Interfaces:**
- Consumes: Task 3 endpoints. Seed via `DestinationCatalogSeeder` slugs (e.g. `mount-pulag`); profiles via `$user->profile()->create([...])` (user_id is uuid — `foreignUuid`).

- [ ] **Step 1:** Write tests: create+host slot & raw token once (digest ≠ token in DB); final-slot join fills room, next join `room_full`; duplicate join idempotent; expired/rotated token rejected; locked/cancelled/completed join 409s; non-member 403 detail+members; non-host lock/complete/cancel/rotate 403; completed→lock invalid 409; host leave 409; member leave frees slot; addon capacity `addon_full`; host-mark attendance, self-confirm with own check-in links, foreign check-in 422, attendance creates no check-in; self-report 422, admin lists+reviews report, non-admin 403; block prevents join; responses contain no `email`/`phone`/`invite_token_digest` keys.
- [ ] **Step 2:** Run `php vendor/bin/phpunit tests/Feature/TripRoomsTest.php --testdox` — expected PASS.
- [ ] **Step 3:** Run full `php artisan test` — expected all pass (80 prior + new).
- [ ] **Step 4:** Commit.

### Task 5: Flutter domain and data

**Files:**
- Create: `mobile/lib/features/trip_rooms/domain/entities/trip_room.dart` (`TripRoom`, `TripRoomMember`, `TripRoomAddon`, `TripRoomInvite`), `domain/repositories/trip_room_repository.dart`, `domain/usecases/trip_room_usecases.dart`
- Create: `data/datasources/trip_room_remote_data_source.dart`, `data/datasources/trip_room_local_data_source.dart`, `data/repositories/trip_room_repository_impl.dart`
- Modify: `mobile/lib/core/di/injection.dart`, `mobile/lib/l10n/app_en.arb` (+ `flutter gen-l10n`), `mobile/lib/core/widgets/app_shell_page.dart` (5th tab `Trips`)

**Interfaces:**
- Consumes: `ApiClient` (paths prefixed `/api/v1`), `CacheThenNetwork`, Drift `CacheEntries`.
- Produces repository: `myRooms()`, `room(id)`, `create(...)`, `update(...)`, `lock/complete/cancel/leave(id)`, `join(token)`, `rotateInvite(id)`, `members(id)`, `addAddon/updateAddon/selectAddon/deselectAddon`, `markAttendance/confirmAttendance`, `report/block/unblock`, `cachedRoom(id)`, `cachedMyRooms()`, `clearUserData()` (keys `trip_room:%`, `trip_rooms:mine`).
- Entities parse snake_case JSON; `TripRoom` carries `joinedCount`, `maxSlots`, `status`, `isHost`, `myAttendanceStatus`, `inviteUrl?`.
- l10n keys: `trips`, `planTrip`, `joinTrip`, `inviteLink`, `createTripRoom`, `maxSlots`, `inviteExpiry`, `slotsFilled` (with placeholders), `lockRoom`, `completeRoom`, `cancelRoom`, `rotateInvite`, `reportMember`, `blockMember`, `attended`, `absent`, `confirmAttendance`, `tripFull`, reuse `host`… (add only missing; keep sentence case).

- [ ] **Step 1:** Remote DS: every method try/catch → `Failure(code)` preserving server `code` (`room_full` etc.).
- [ ] **Step 2:** Local DS: `cacheRoom`/`cacheMyRooms` write `CacheEntries`; reads return `(TripRoom, fetchedAt)`; `clearUserData` deletes `trip_room:%` + `trip_rooms:mine`.
- [ ] **Step 3:** Repository: network-first, cache on success, offline/timeout fallback to cache for reads only; mutations rethrow typed failures. Wire `clearUserData` into existing `onSignedOut` in DI.
- [ ] **Step 4:** `flutter analyze` — expected no issues. Commit.

### Task 6: Flutter presentation

**Files:**
- Create: `mobile/lib/features/trip_rooms/presentation/cubit/trip_room_cubit.dart` (`TripRoomsCubit` list+join+create; `TripRoomCubit` detail+actions), `presentation/pages/trip_rooms_page.dart`, `presentation/pages/trip_room_detail_page.dart`, `presentation/pages/create_trip_room_page.dart`
- Modify: `mobile/lib/core/router/app_router.dart` (`/trip-rooms`, `/trip-rooms/new` before `/{id}`, `/trip-rooms/{id}`), `.../destination_detail_page.dart` ("Plan a trip" button), `.../whats_next_page.dart` (card "Plan trip" action seeding create)

**Interfaces:**
- Consumes: Task 5 use cases/entities.
- Produces: list page (room cards, stale label when `fromCache`), detail page (status chip, members w/ report+block overflow, addon chips w/ capacity, attendance buttons, host actions incl. rotate+copy invite, leave), create page (destination name preselected or catalog picker via existing `ListDestinations`, title/subtitle fields, date+time pickers, slots stepper 2–100, expiry radio 24h/7d).
- Design per skill §4/§5 room card; domain flow functional first, polish pass after.

- [ ] **Step 1:** Cubits: emit loading/result/error; optimistic nothing for mutations — refetch room after success; typed failure message from `Failure.message`.
- [ ] **Step 2:** Pages + router + entry points; 48px targets; `Semantics` labels on status/slots.
- [ ] **Step 3:** Tests `mobile/test/features/trip_rooms/trip_rooms_test.dart`: offline cached room renders stale; join by token navigates to detail; member sees no host actions; `room_full` shows server message. Mirror `whats_next_test.dart` MockClient harness (disableAnimations, `ensureVisible` before taps).
- [ ] **Step 4:** `flutter analyze && flutter test` — expected no issues, all pass. Commit.

### Task 7: Verify and finish

- [ ] **Step 1:** Full suites: `php artisan test` (api), `flutter analyze && flutter test` (mobile) — expected all pass.
- [ ] **Step 2:** Hot restart running emulator; `get_runtime_errors` clear — expected none. Screenshot list+detail.
- [ ] **Step 3:** Design-pass touch-ups only if screenshots show token/layout violations; retest.
- [ ] **Step 4:** Final commit(s) via plumbing, trailers empty, tree clean. Report: endpoints, deferred items (Pages host name needed from user), test counts.
