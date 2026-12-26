# Platform Foundation Design

Date: 2026-12-25  
Status: realigned to merged Notion plan, including Dec 25 review findings  
Sources:
- [Product plan](../../../overall_pland.md)
- [Platform foundation brief](../../features/00-platform-foundation.md)
- [Offline-first brief](../../features/00-03-offline-first.md)
- [PostgreSQL schema contract](../../../database/schema/00-foundation.sql)
- [Local store contract](../../../database/local/schema.sql)
- Notion: [Summit Tracking & Joiner App](https://app.notion.com/p/4410f6163d55813ab366ddc51fe1e544)
- Notion: [Platform foundation](https://app.notion.com/p/4410f6163d558135be42c130846296f6)

## Goal

Stand up a monorepo shell that later features can extend: Laravel API core, Flutter app core, PostgreSQL identity tables, a Drift database that opens on launch, a written performance budget, and one localization source.

This slice does not ship register/login, Google/Apple sign-in, onboarding, catalog, GPS, Rive, cache-then-network reads, or outbox sync.

Delivery order: Foundation → Offline-first → Onboarding → Login and registration.

## Decisions

| Topic | Choice |
| --- | --- |
| Layout | Monorepo: `api/` Laravel, `mobile/` Flutter; `database/` and `docs/` stay at root |
| Auth depth | Thin shell. Sanctum is wired. Email, Google, and Apple sign-in wait for Login and registration |
| Bootstrap | Official scaffolds on local Homebrew PostgreSQL 18.7 with PostGIS 3.7.1 |
| Offline split | Foundation opens Drift and `core/storage`. Cache reads, outbox replay, and sync belong to Offline-first |
| Performance | Written budget now: install under about 50 MB, cold start under 3 seconds on a ~3 GB RAM budget Android phone. Device measurement waits for a runnable Android build |
| Language | Launch copy is plain English. All user-facing strings live in one localization source so Taglish can be added in Release 2 |
| Operations | Daily PostgreSQL backups with 7–30 day retention and a monthly restore test. Crash reporting with Sentry or Firebase Crashlytics. Monthly cost notes for hosting, maps, and SMS |
| Privacy | Privacy notice linked in the app and store listing. Raw GPS evidence kept 12 months, then reduced to the verified result. Consent and account deletion wait for Login and registration |
| Maps | Mapbox on the free tier |
| Schema | Re-run validation after the Dec 25 additions before treating the contract as current |

## Architecture

```
taraG/
  api/                 Laravel
  mobile/              Flutter
  database/schema/     PostgreSQL/PostGIS contract
  database/local/      Drift/SQLite contract
  docs/features/       Feature briefs
```

- Client: Flutter, feature-first Clean Architecture, `flutter_bloc`, GetIt
- API: Laravel, Sanctum, policies, `/api/v1`
- Server data: PostgreSQL 18 + PostGIS
- Local data: Drift/SQLite from `database/local/schema.sql`
- Production schema history: Laravel migrations. SQL files remain the design contract

Request path: Flutter `ApiClient` → `/api/v1/...` with `X-Request-Id` → Laravel middleware → controller/policy → JSON resource or typed error.

## Laravel (`api/`)

Owns:

- UUID `users`, `user_profiles`, `user_blocks` from `00-foundation.sql`
- `users.email` and `users.password_hash` are nullable so later Google/Apple accounts can exist without a password
- `User`, `Profile`, `UserBlock` models and profile policies
- Sanctum installed and configured; no auth routes in this slice
- Request-ID middleware
- JSON errors: `{ "code", "message", "request_id" }`
- Cursor pagination helpers: `data` + `meta.next_cursor`
- UTC ISO-8601 timestamps; UUID string IDs
- `GET /api/v1/health` for app, database, and queue
- Queue and scheduler configuration
- Structured logs that keep request IDs and omit tokens, passwords, and GPS

First migration is generated from `database/schema/00-foundation.sql`. Do not apply bootstrap SQL to a production database.

Private endpoints reject missing or revoked tokens once Sanctum middleware is attached. Auth feature tests that need register/login wait for the auth slice; this slice still proves unauthenticated rejection on a sample private route.

## Flutter (`mobile/`)

Owns:

- `core/network`: `ApiClient`, timeouts, `try/catch` on every HTTP call
- `core/error`: typed failures mapped before Bloc
- `core/di`: GetIt registration for core services
- `core/storage`: Drift database opened at startup from the local schema contract
- Secure storage abstraction for a future access token
- Router guards and a placeholder home
- Bloc observer
- One localization source for user-facing strings; launch copy is plain English
- Written performance budget: install under about 50 MB; cold start under 3 seconds on a budget Android phone with about 3 GB RAM

Rules:

- UI and Blocs never call HTTP or SQLite directly
- Access tokens never go in Drift
- Feature folders stay empty until their slices
- Declare repository interfaces only. Implementations that cache, queue, or sync wait for Offline-first

On launch the local store opens and the contract tables exist: `cache_entries`, `cached_destinations`, `cached_checkins`, `cached_saved_destinations`, `outbox_mutations`, and `queued_gps_evidence`. Foundation does not read cached feature rows, enqueue mutations, or upload queued GPS evidence.

## Failures

Client and server use these codes: `offline`, `timeout`, `unauthenticated`, `forbidden`, `validation`, `rate_limited`, `server_error`.

- Preserve entered data where safe
- Retry only idempotent operations
- Never retry a non-idempotent write without an idempotency key
- Health fails closed if database or queue is down
- Error bodies and logs never include tokens, passwords, reset secrets, or GPS

## Tests

Laravel:

- Health success and dependency failure
- Request ID on responses
- JSON error shape
- Unauthenticated rejection on a sample private route
- Foundation migration up/down, including nullable email and password hash

Flutter:

- Exception-to-failure mapping
- `ApiClient` timeout and offline paths
- GetIt core registration
- Local store opens and contract tables exist
- Placeholder strings resolve from the localization source

Smoke: Laravel boots against PostgreSQL 18 and `/health` returns OK.

Auth Bloc tests, register/login feature tests, Google/Apple tests, cached-offline repository tests, and on-device performance measurement are out of this slice.

## Out of scope

- Onboarding UI and preference sync
- Register, login, password reset, logout, `/me`, Google, Apple, phone OTP
- Destination catalog, check-ins, leaderboards, What's Next, Trip Rooms
- Overpass jobs, broadcasting, object storage uploads
- Rive
- Cache-then-network streams, outbox replay, connectivity sync, 7-day GPS upload
- Taglish copy
- On-device install-size and cold-start measurement

## Schema validation

Schema validation was re-run after the Dec 25 additions. `database/schema/schema.sql` applied twice on PostgreSQL 18.7 with PostGIS 3.7.1, with 38 public tables. Platform foundation no longer waits on that blocker.

## Acceptance

- Monorepo contains runnable `api/` and `mobile/`
- Foundation migration creates identity tables, with nullable email and password hash
- `/api/v1/health` reports app, database, and queue
- Responses carry `request_id`; errors use the JSON contract
- Flutter maps transport failures to typed failures
- Drift opens on launch with the local contract tables
- A written performance budget exists
- User-facing strings come from one localization source
- Backup, crash-reporting, privacy-notice, and GPS-retention rules are written
- No register/login screens or auth endpoints ship in this slice
