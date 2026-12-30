# Track Records — Domain Slice Design

Date: 2026-12-30  
Status: approved  
Sources:
- `docs/features/02-track-records.md`
- `database/schema/02-track-records.sql`
- Notion: [Track records](https://app.notion.com/p/4410f6163d5581e2976bc4180a0cdae8)

## Goal

Ship the Track Records domain vertical slice (Laravel migrations, verification
and scoring service, API endpoints, admin review API, Flutter offline-first
feature, and tests) so users can log manual visits and GPS-verified check-ins
without mixing personal history and competitive scoring. Visual polish follows
in a dedicated Track Records design pass.

## Architecture

### 1. Laravel API & Schema (`api/`)

#### Migration (`2026_12_30_000006_create_track_records_tables.php`)
- `user_checkins`: `id` (uuid PK), `user_id`, `destination_id`, `trail_id`,
  `method` (`manual` | `gps`), `verification_status` (`not_required` |
  `pending` | `verified` | `rejected` | `needs_review`), `logged_at`,
  `verified_at`, `uploaded_at`, `distance_m`, `claim_radius_m`,
  `awarded_points`, `idempotency_key`, `rejection_code`, `review_reason`,
  `reviewed_at`, `reviewed_by_user_id`, timestamps, soft deletes. Unique index
  on `(user_id, idempotency_key)`.
- `checkin_gps_evidence`: `checkin_id` (PK/FK -> `user_checkins`),
  `latitude`, `longitude`, `accuracy_m`, `captured_at`, `device_at`,
  `uploaded_at`, `is_mock`, `device_compromised`, `fix_count`,
  `dwell_seconds`, `expires_at` (`created_at + 12 months`), `created_at`.
- `point_events`: `id` (uuid PK), `user_id`, `checkin_id` (unique FK ->
  `user_checkins`), `destination_id`, `region`, `points`, `scoring_month`
  (`YYYY-MM`), `created_at`.

#### Verification & Scoring (`TrackRecordService`)
- **Manual (`POST /api/v1/check-ins/manual`)**:
  - Idempotent on `(user_id, idempotency_key)`.
  - Inserts `method = 'manual'`, `verification_status = 'not_required'`,
    `awarded_points = 0`. Never creates a `point_events` row.
- **GPS (`POST /api/v1/check-ins/gps`)**:
  - Idempotent on `(user_id, idempotency_key)` — replayed keys return the
    original check-in without creating duplicate rows or point events.
  - Computes geodesic distance `distance_m` from `(latitude, longitude)` to
    destination summit coordinates; freezes `claim_radius_m` (default 100 m).
  - Applies checks in order inside one DB transaction:
    1. `is_mock == true` → `rejected` (`mock_location`), 0 pts
    2. `accuracy_m > 50` → `rejected` (`poor_accuracy`), 0 pts
    3. `distance_m > claim_radius_m` → `rejected` (`outside_radius`), 0 pts
    4. `fix_count < 2 && dwell_seconds < 120` → `rejected` (`insufficient_dwell`), 0 pts
    5. `uploaded_at - gps_fix_at > 7 days` → `needs_review` (`late_upload`), 0 pts
    6. `|gps_fix_at - device_at| > 15 min` or `gps_fix_at > uploaded_at + 2 min` or `device_at > uploaded_at + 2 min` → `needs_review` (`time_discrepancy`), 0 pts
    7. `device_compromised == true` → `needs_review` (`device_compromised`), 0 pts
    8. Otherwise `verified`: base points by difficulty (`minor: 100`,
       `major: 200`, `technical: 300`). Awards `0` if trail status on
       `logged_at` was `closed` (`closed_trail`) or user already has a scored
       verified check-in for that destination in that `YYYY-MM`
       (`monthly_repeat`). When `awarded_points > 0`, writes one
       `point_events` row in the same transaction.
- **Admin review (`POST /api/v1/admin/check-ins/{checkIn}/approve` & `/reject`)**:
  - Requires authenticated admin user (`is_admin`).
  - Only transitions `needs_review` records.
  - Approve: sets `verification_status = 'verified'`, computes & freezes
    points, writes `point_events` (scoring in climb month if not finalized,
    otherwise current month), records `reviewed_at` & `reviewed_by_user_id`.
  - Reject: sets `verification_status = 'rejected'`, `awarded_points = 0`,
    stores `review_reason`, `reviewed_at`, `reviewed_by_user_id`.
- **Reads (`GET /api/v1/me/check-ins`, `GET /api/v1/me/stats`)**:
  - Returns check-in history (never raw `latitude`/`longitude` from
    `checkin_gps_evidence`) and aggregate stats (`verified_count`,
    `manual_count`, `current_month_points`, `total_points`).

### 2. Flutter Offline-First Slice (`mobile/lib/features/track_records/`)

- **Domain**:
  - Entities: `TrackRecord`, `TrackRecordStats`, `GpsReading`.
  - `LocationService` interface (injectable; permission check + reading
    capture) with a default stub implementation until a platform GPS plugin is
    added.
  - `TrackRecordsRepository` interface + use cases (`LogManualVisit`,
    `SubmitGpsCheckIn`, `ListTrackRecords`, `GetTrackRecordStats`).
- **Data**:
  - `TrackRecordsRemoteDataSource`: wraps all HTTP calls in `try/catch` and
    maps to typed `Failure`s via `ApiClient`.
  - `TrackRecordsLocalDataSource`: reads/writes existing `CachedCheckins`
    Drift table.
  - `TrackRecordsRepositoryImpl`:
    - Manual visit: writes `pending_upload` to `CachedCheckins` + enqueues in
      existing `OutboxStore` (synced via `OutboxProcessor`), and attempts
      immediate sync when online.
    - GPS check-in: posts online when connected; on offline/network error
      enqueues in existing `GpsQueue` + writes `pending_upload` to
      `CachedCheckins`, auto-uploading via `SyncCoordinator.uploadGps` when
      connectivity returns.
    - History & stats: cache-then-network from `CachedCheckins`.
- **Presentation (plain domain UI)**:
  - `CheckInBloc` (`permissionDenied`, `capturing`, `submitting`, `pendingUpload`,
    `verified`, `needsReview`, `rejected`, `manualSaved`, `error`).
  - `TrackRecordsCubit` (history + stats + offline banner).
  - `CheckInPage` (`/destinations/{id}/check-in`, opened from `Log climb` on
    `DestinationDetailPage`) and `TrackRecordsPage` (`/track-records`, opened
    from `Track Records` in `CatalogListPage` AppBar).

## Verification

- **Laravel PHPUnit** (`api/tests/Feature/TrackRecordsTest.php`):
  - Distance boundaries (`radius - 1`, `radius`, `radius + 1`)
  - Accuracy > 50 m rejection, dwell/2-fix rejection, mock rejection
  - 15 min vs 15 min + 1 s, future clock > 2 min, > 7 days late, and rooted
    device `needs_review` flagging
  - Idempotency (no duplicate check-ins or point events), monthly repeat,
    closed trail on climb date
  - Admin approve/reject transitions and non-admin 403
  - Privacy: responses never expose raw GPS coordinates
- **Flutter tests**:
  - `TrackRecordsRepositoryImpl` offline manual & GPS queue + reconnect sync
  - `CheckInBloc` permission, pending, verified, and rejected states
  - `CheckInPage` and `TrackRecordsPage` widget tests + `flutter analyze`

## Out of Scope

- Editorial outdoor / Rive gamified design pass for Track Records (next pass)
- Platform GPS plugin (`geolocator`) integration
- Filament admin UI (API endpoints only in this slice)
- Leaderboards screen (Sequence 11)
