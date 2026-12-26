# Offline-First Architecture

## Outcome
Keep core app flows usable without a network by reading from local storage first
and syncing later. This is an architecture rule for every feature, not a
separate screen.

Reference: [Flutter offline-first support](https://docs.flutter.dev/app-architecture/design-patterns/offline-first).

This app is offline-first for previously loaded data and queued personal writes.
It is not an offline navigation or emergency-safety product.

## Architecture
Repositories are the single source of truth. Each repository combines:
- a remote data source (Laravel API)
- a local data source (Drift/SQLite)

UI and Blocs never talk to HTTP or SQLite directly. Map remote and local models
into domain entities inside the repository.

Local schema owner: `database/local/`.

## Reading data
Default read path is a stream:
1. Emit cached local data immediately when it exists.
2. Fetch remote data.
3. Write the remote result locally and emit it.

If there is no cache and the network fails, emit a typed offline/empty failure.
Show cached data as cached when freshness matters, such as leaderboards.

Pull-to-refresh and app resume trigger a sync. Do not require a live connection
to open a previously loaded screen.

## Writing data
Choose one policy per write:

- **Offline-first write:** save locally first, mark unsynced, then try the API.
  Use for personal, idempotent actions: onboarding draft, manual check-in,
  saved destinations, preference edits.
- **Online-only write:** call the API first, then update local storage only
  after success. Use when the server must decide the outcome: login,
  registration, password reset, GPS verification, leaderboard points, What's
  Next pick, Trip Room join/capacity, community moderation.

Never show a GPS check-in as verified, or award points, while it is only stored
locally.

## Synchronization
- Outbox rows store `synchronized = false` until the API accepts them.
- Sync on connectivity restore, app resume, and explicit refresh.
- Retry only idempotent operations, using the existing idempotency key.
- Background work stays conservative in Release 1: no aggressive periodic
  timers. Add `workmanager` later only if resume/connectivity sync is not enough.
- Trip Room realtime remains online-only; on reconnect, refetch REST state.

## Feature policy

| Feature | Offline read | Write policy |
| --- | --- | --- |
| Onboarding | Local draft | Offline-first local draft |
| Login/registration | Cached session only | Online-only |
| Catalog | Last fetched destinations | Online-only admin writes |
| Track records | Cached history and stats | Manual: offline-first. GPS: capture locally, queue up to 7 days, verify online |
| Leaderboards | Last completed snapshot | Online-only |
| What's Next | Last result and saves | Pick: online-only. Save: offline-first |
| Trip Rooms | Last fetched room | Online-only |
| Community sites | Own submission list | Draft locally; submit online-only |
| Trail Twin | Last recap/match | Privacy change: online-only |

## Acceptance criteria
- A previously loaded catalog, record list, and saved destinations open offline.
- A manual check-in created offline appears immediately as pending and syncs once.
- A GPS check-in created offline never appears verified until the server accepts it.
- Queued GPS check-ins upload automatically when connectivity returns.
- Queued GPS evidence expires after 7 days and never appears in public records.
- Each queued GPS check-in stores GPS-fix time, device time, and upload time.
  A time discrepancy is a gap of more than 15 minutes between GPS-fix time
  and device time at capture, or a GPS-fix or device time more than 2 minutes
  after server upload time. A time discrepancy, or an upload more than 7 days
  late, is flagged for review and earns no points.
- Online-only actions fail with a typed offline error and do not pretend to succeed.
- Replaying a queued write with the same idempotency key does not duplicate data.

## Tests
- Repository tests for cache-then-network streams and fallback failures.
- Outbox tests for unsynced → synced transitions and idempotent replay.
- Bloc tests for cached, pending, synced, and offline-error states.
