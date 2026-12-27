# Destination Catalog Design

Date: 2026-12-27  
Status: approved  
Sources:
- [Destination catalog brief](../../features/01-destination-catalog.md)
- [Offline-first brief](../../features/00-03-offline-first.md)
- [Login and registration design](2026-12-26-login-registration-design.md)
- [PostgreSQL catalog contract](../../../database/schema/01-destination-catalog.sql)
- [Local store contract](../../../database/local/schema.sql)
- Notion: [Destination catalog](https://app.notion.com/p/4410f6163d5581379c8ec5eeeee6a6a2)

## Goal

A signed-in user lands on a plain catalog list instead of placeholder home.
They can filter by category and difficulty, open a destination, and read
difficulty, registration, guide, fees, access status, and last checked.
Missing values show `unknown`. A status not checked for 90 days also shows
`unknown`. After the catalog has loaded once, the same list and detail stay
readable offline.

This slice seeds six verified curated destinations, each with one main trail.
List and detail APIs are public and return verified destinations only. The
Flutter catalog still opens only after sign-in.

This slice does not ship OSM import, admin, Mapbox, closure reports, saves,
photos, or the catalog design pass.

## Decisions

| Topic | Choice |
| --- | --- |
| Scope | Read path: curated seed, public list and detail, Flutter list and detail, offline after first load |
| Seed | Six verified curated fixtures. The 30–50 launch pack waits |
| Access | Public read APIs. Flutter catalog opens only after sign-in |
| List controls | Category and difficulty filters, cursor pages. Name search and `bounds` wait |
| Screens | Plain layout on existing theme tokens. Catalog design pass later |
| Home actions | Sign out on the catalog list app bar. Retry appears there only when onboarding sync is pending |
| Cache | Typed Drift `cached_destinations`. Emit cache first, then refresh |
| OSM, admin, Mapbox, closures | Later slices of this feature |

## Architecture

```
Signed-in launch
  -> Catalog list
    -> GET /api/v1/destinations?category=&difficulty=&cursor=
      -> emit cached_destinations first
      -> refresh, write cache, emit again
    -> Destination detail
      -> GET /api/v1/destinations/{id}
        -> emit cached payload first
        -> refresh, write cache, emit again
```

Keep Laravel, Sanctum, Flutter feature-first Clean Architecture, flutter_bloc,
and GetIt. Catalog is a new `features/catalog/` module. Auth stays unchanged
except routing: authenticated home becomes the catalog list.

Laravel owns the migration from `database/schema/01-destination-catalog.sql`
for destinations, aliases, trails, and status events. Production still uses
migrations, not bootstrap SQL. A seeder inserts the six verified fixtures.
Public reads need no token. Responses select display fields only.

Flutter repository is the source of truth: Drift `cached_destinations` plus
the API. List uses a Cubit. Detail uses a Bloc. UI never talks to HTTP or
SQLite. Every HTTP call uses `try/catch`. Offline filters run on the cached
rows.

## API

`GET /api/v1/destinations`

- Public. No token
- Query: `category`, `difficulty`, `cursor`. `bounds` is ignored in this slice
- Invalid `category` or `difficulty`: `422` validation
- Returns only `verified`, not deleted
- Order: `name`, then `id`. Page size 20
- Envelope: `{ "data": [...], "meta": { "next_cursor": ... } }`
- List item: `id`, `name`, `slug`, `category`, `difficulty`, `region`,
  `elevation_m`, `latitude`, `longitude`, `access_status`,
  `access_status_checked_at`
- `difficulty` is the destination value, which mirrors the main trail
- Public `access_status` comes from the main trail. Missing
  `access_status_checked_at`, or a check older than 90 days, returns `unknown`

`GET /api/v1/destinations/{destination}`

- Public. No token
- Success: `{ "data": { ...list fields, province, municipality,
  estimated_duration_minutes, jump_off_name, claim_radius_m, trail } }`
- `trail`: `id`, `name`, `difficulty`, `access_status`,
  `access_status_source_url`, `access_status_checked_at`,
  `registration_required`, `registration_note`, `guide_required`, `fees_text`
- Missing registration, guide, or fees: JSON `null`. The app displays
  `unknown`
- Unknown, unverified, archived, or deleted id: `404`
  `{ "code": "not_found", ... }`

Never return import payloads, `source_ref`, `curated_fields`, or unverified
rows. Never log full request bodies.

## Data

Laravel migrations, not bootstrap SQL on production.

This slice creates:

- `destinations`
- `destination_aliases`
- `destination_trails`
- `destination_trail_status_events`

`destination_import_runs`, `destination_import_links`, and
`destination_closure_reports` wait for OSM import and closure reports.

Each fixture is `source = curated`, `status = verified`, one main trail, and
at least one status event. Destination `difficulty` matches the main trail.
The seeder is idempotent on `slug`.

Fixtures:

| Name | Category | Difficulty | Region | Status case |
| --- | --- | --- | --- | --- |
| Mount Pulag | peak | major | CAR | open, recent check |
| Mount Apo | peak | technical | Region XI | open, recent check |
| Mount Batulao | peak | minor | Region IV-A | closed, recent check |
| Mount Pinatubo | peak | major | Region III | checked more than 90 days ago |
| Mount Daraitan | peak | minor | Region IV-A | missing registration, guide, and fees |
| Mines View Park | viewpoint | minor | CAR | open, recent check |

Local Drift keeps using `cached_destinations`. The row stores list fields plus
the full JSON payload for detail. Offline list filters read `category` and
`difficulty` on those rows. No catalog writes go through the outbox.

## Flutter

Authenticated launch opens the catalog list, not placeholder home. Sign out
still returns to the auth gate.

Routes:

- `/` signed-in: catalog list
- `/destinations/{id}`: destination detail

List screen: plain `AppBar` with Sign out. Retry appears in the app bar only
when onboarding sync is pending. Category and difficulty filters. Cursor list.
Tap a row to open detail. Loading, empty, error, and offline-cached states.

Detail screen: back arrow. Name, category, difficulty, region, elevation, and
the main-trail fields. Missing registration, guide, or fees show `unknown`.
Stale status shows `unknown`.

List Cubit owns filters, paging, and load state. Detail Bloc owns one
destination. Widgets own no repository calls. Copy comes from
`mobile/lib/l10n/app_en.arb`. Screens stay plain: existing theme tokens, no
blob photos, no map, no editorial catalog chrome.

Offline: if cache exists, show it and refresh when the network returns. If
there is no cache and the device is offline, show the typed offline error.
Pull-to-refresh retries.

Routing stops using `PlaceholderHomePage`. Delete that page if nothing else
references it, including tests.

## Errors

| Case | Client |
| --- | --- |
| Invalid category or difficulty | Field errors from the API |
| Empty list or empty filter | Empty state. No fake destinations |
| Destination missing or not public | Detail shows not found |
| Offline / timeout, cache present | Show cached list or detail |
| Offline / timeout, no cache | Typed offline or timeout |
| Server error | Typed server error. Keep any cached rows |
| Sign out | Clears the session and opens the auth gate |

## Tests

Laravel:

- Public list returns only verified destinations
- Category and difficulty filters compose and stay cursor-paginated.
  Pagination tests insert extra verified rows beyond the six fixtures
- Invalid filters return `422`
- Stale or missing `checked_at` returns `unknown`
- Detail returns trail fields; missing registration, guide, or fees are `null`
- Unverified, archived, deleted, or unknown ids return `404`
- Responses omit `source_ref`, `curated_fields`, and import payloads
- Seeder is idempotent on `slug`
- Existing auth, onboarding, and health tests still pass

Flutter:

- List Cubit: cache first, then refresh; offline with cache; offline with no
  cache; filters
- Detail Bloc: cache first, then refresh; not found; offline
- Widget: signed-in launch opens catalog; Sign out; Retry when sync is
  pending; missing values show `unknown`
- Existing auth, onboarding, Flutter, and Laravel tests still pass

## Out of scope

- OSM import, Overpass jobs, admin, verify/archive
- Mapbox, `bounds`, name search
- Closure reports and the admin review queue
- Saves, check-ins, conquered/visited history
- Photos, blob cards, glass stats, catalog design pass
- 30–50 launch pack
- Guest browsing in the app
- Settings screen and logout-all UI
- Google, Apple, account deletion
- Marking Destination catalog or Login Status Done
