# Platform Foundation

## Outcome
Provide authenticated Laravel APIs and a Flutter shell that every feature can
extend without sharing business logic across feature boundaries.

## Scope
- Laravel UUID user identity, profiles, policies, and Sanctum infrastructure.
- PostgreSQL/PostGIS, queues, scheduler, object storage, broadcasting.
- Flutter core networking, typed failures, dependency injection, Bloc observer.
- Local Drift/SQLite store and repository contracts used by
  [Offline-first architecture](00-03-offline-first.md).
- Structured logs, request IDs, health checks, crash/error reporting with
  Sentry or Firebase Crashlytics.
- Daily automated PostgreSQL backups with 7–30 day retention, and a monthly
  restore test.
- Privacy notice linked in the app and the store listing.
- Raw GPS evidence kept 12 months, then reduced to the verified result.
- Monthly cost notes for hosting, maps, and SMS.
- Maps use Mapbox on the free tier.
- Performance budget: install size under about 50 MB; cold start under 3
  seconds on a budget Android phone with about 3 GB RAM that is a few years
  old.
- Launch copy is plain English. All user-facing strings live in one
  localization source so Taglish can be added later without code changes.

## Contracts
- API prefix: `/api/v1`; JSON errors contain `code`, `message`, `request_id`.
- Timestamps are UTC ISO-8601; IDs are UUID strings.
- List endpoints use cursor pagination with `data` and `meta.next_cursor`.
- HTTP calls are wrapped in `try/catch`; infrastructure exceptions map to
  domain failures before reaching Bloc.
- Feature code depends on domain interfaces, never Laravel/HTTP DTO details.

## Implementation slice
- Laravel: `User`, `Profile`, policies, exception renderer, request-ID
  middleware, queue/health configuration.
- Flutter: `core/network`, `core/error`, `core/di`, `core/storage`, secure
  storage abstraction, and router guards. Form behavior is owned by
  [Login and Registration](00-02-authentication.md).
- Database owner: `database/schema/00-foundation.sql`.
- Local store owner: `database/local/schema.sql`.
- No schema change for the performance budget or localization source.

## Failure states
Offline, timeout, unauthenticated, forbidden, validation, rate-limited, server
error. Preserve entered data where safe and never retry non-idempotent writes
without an idempotency key.

## Acceptance criteria
- Private endpoints reject missing/revoked tokens.
- Logs correlate client-visible request IDs without logging tokens or GPS.
- Queue and database health failures are observable.
- The local Drift store opens on launch. Cached reads, outbox replay, and sync
  belong to Offline-first architecture.
- The written performance budget exists. Device measurement waits until a
  runnable Android build exists.
- User-facing strings come from one localization source.
- Daily backups run with 7–30 day retention, and a restore is tested monthly.
- Crashes are reported to Sentry or Firebase Crashlytics.
- The privacy notice is linked in the app and the store listing.
- Raw GPS evidence older than 12 months is reduced to the verified result.
- The full schema, including the Dec 25 additions, applies twice in a
  disposable database with zero invalid constraints.

## Tests
- Laravel feature tests for auth, policy denial, validation, and rate limits.
- Flutter unit tests for exception-to-failure mapping and auth Bloc transitions.
- Integration smoke test: authenticated profile fetch against PostgreSQL.
