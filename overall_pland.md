# Summit Tracking & Joiner App

## Product boundary
A mobile-first outdoor platform for discovering destinations, organizing trips,
recording visits, and comparing verified activity. The core loop is:

`Discover → Organize → Conquer → Compare → repeat`

The first release is not a navigation or emergency-rescue product. It does not
provide turn-by-turn routing, offline safety guarantees, payments, or equipment
rental fulfillment.

## Architecture
- **Client:** Flutter, feature-first Clean Architecture, `flutter_bloc`, GetIt.
- **API:** Laravel, Sanctum tokens, policies, queues, events, API Resources.
- **Data:** PostgreSQL + PostGIS; Laravel migrations become the production
  history. [`database/schema/schema.sql`](database/schema/schema.sql) is the
  executable design contract.
- **Offline-first:** repositories are the single source of truth and combine a
  local Drift/SQLite store with the remote API. Follow
  [Flutter offline-first support](https://docs.flutter.dev/app-architecture/design-patterns/offline-first)
  and [`docs/features/00-03-offline-first.md`](docs/features/00-03-offline-first.md).
- **Realtime:** broadcast only active Trip Room membership/status events.
- **External data:** Overpass API behind a queued adapter with throttling,
  retries, provenance, and `try/catch`.
- **Animation:** Rive is presentation-only. Domain state drives typed animation
  inputs; animation state never decides business outcomes.

## Delivery order
1. [Platform foundation](docs/features/00-platform-foundation.md)
2. [Offline-first architecture](docs/features/00-03-offline-first.md)
3. [Onboarding](docs/features/00-01-onboarding.md)
4. [Login and registration](docs/features/00-02-authentication.md)
5. [Destination catalog](docs/features/01-destination-catalog.md)
6. [Track records](docs/features/02-track-records.md)
7. [Leaderboards](docs/features/04-leaderboards.md)
8. [What's Next](docs/features/03-whats-next.md)
9. [Trip Rooms](docs/features/05-trip-rooms.md)
10. [Community sites](docs/features/06-community-sites.md)
11. [Trail Twin](docs/features/07-trail-twin.md)
12. [Rive experience contracts](docs/features/08-rive-experience.md)

Each feature must ship as a vertical slice: schema migration, domain rules,
Laravel endpoint/job, Flutter states, failure UI, tests, and telemetry.

## Release gates

### Release 1 — Solo MVP
- New users complete concise onboarding, register, and resume authenticated.
- Returning users can sign in with email, Google, or Apple on iOS, reset a
  password, and sign out securely.
- Previously loaded catalog, records, saves, and rankings remain readable offline.
- Manual check-ins and saves queue locally and sync when connectivity returns.
- GPS check-ins may be captured offline, stay pending upload, and sync within 7 days.
- Uploads more than 7 days late are flagged for review and earn no points.
- A time discrepancy is a gap of more than 15 minutes between GPS-fix time and
  device time at capture, or a GPS-fix or device time more than 2 minutes after
  server upload time. Flag for review and award no points.
- Curated catalog contains 30–50 verified launch destinations.
- Users can record manual visits and GPS-verified check-ins.
- Only verified GPS check-ins generate leaderboard points.
- Global and regional monthly rankings explain their score. Quarterly rankings
  come later. Regions follow PSGC: Region I–XIII, CAR, NCR, BARMM, and NIR.
  A climb counts toward the destination's region. Home region is optional
  profile info and is not used for scoring.
- Points follow difficulty labels: minor 100, major 200, technical 300.
- Only one verified climb per mountain per month scores.
- What's Next returns an eligible destination and allows saving it. Unknown
  trails appear with a "status not recently checked" label. Closed trails stay
  hidden.
- Catalog data is stored per trail, with one main trail per mountain at launch.
  Difficulty labels are minor, major, or technical. Each trail stores dated
  status periods: status, from, to, source, and checked_at.
- Registration shows a consent screen for location and summit evidence
  (Data Privacy Act, RA 10173). A privacy notice is linked in the app and the
  store listing. Raw GPS evidence is kept 12 months, then reduced to the
  verified result. Users can delete their account in the app, and a web
  deletion link is provided.
- Jarren reviews flagged check-ins and closure reports in one Laravel admin
  queue. Approve awards points; reject awards none, with a reason shown to the
  user. An approved late check-in scores in the month of the climb if that
  month's board is not finalized, otherwise in the current month. Target review
  time is under 72 hours.
- A GPS check-in is valid within a summit radius of about 100 m, configurable
  per destination, with reported accuracy of 50 m or better, and dwell time or
  at least 2 fixes over 2 minutes or more. Mock locations are rejected. Rooted
  or jailbroken devices are flagged for review.
- Operations: daily automated PostgreSQL backups with 7–30 day retention and a
  monthly restore test; crash reporting with Sentry or Firebase Crashlytics;
  maps use Mapbox on the free tier; monthly cost notes for hosting, maps, and
  SMS.
- Release 1 success metrics: onboarding completion at least 60%, share of
  check-ins verified without manual review at least 85%, and 30-day retention
  of users who log a climb.
- Re-run schema validation after the Dec 25 additions. If the schedule slips,
  move user closure reports to Release 2 first, keep admin-set status, and keep
  the review queue minimal.

### Release 2 — Social
- Hosts create Trip Rooms and share expiring invite links on Cloudflare Pages,
  `https://<project>.pages.dev/join/...`.
- Capacity is enforced transactionally; duplicate membership is impossible.
- Hosts record attendance; each attendee confirms their own check-in.
- Community submissions are isolated from the public catalog until approved.
- Trip Room members can report or block a host or another member. Reports go
  to the admin queue. Invite links use Cloudflare Pages. Pick the Pages
  project name before Release 2. A custom domain can be attached later. When a
  Google or Apple sign-in matches an existing verified email, ask the user to
  confirm and link the accounts.

### Release 3 — Retention
- Quarterly Trail Twin uses frozen, reproducible profile snapshots.
- Users can opt out of matching and public recap sharing.
- Share cards contain no precise GPS coordinates or private trip details.

## Product rules

### Destination population
1. **OSM seed:** ingest peaks, campsites, viewpoints, paths, and hiking routes
   for configured bounding boxes. Store OSM identifiers and import provenance.
2. **Curated launch pack:** verify names, aliases, difficulty, duration,
   jump-off point, claim radius, trail difficulty, registration, guide, fees,
   and access status.
3. **Community expansion:** check candidates within 300 m. Approval creates a
   catalog destination; three unique verified visits may qualify a submission
   for moderation but never bypass duplicate or safety review.

### Check-ins and scoring
- `manual` records personal history and Trail Twin activity; it awards no
  competitive points.
- `verified_gps` requires a captured point within the destination summit radius
  (about 100 m by default), reported accuracy of 50 m or better, and dwell
  time or at least 2 fixes over 2 minutes or more. Mock locations are rejected.
  Rooted or jailbroken devices are flagged for review. The server calculates
  distance and awards points.
- Score a check-in using the trail's dated status on the check-in date.
  Unknown still scores.
- Difficulty labels map to points: `minor = 100`, `major = 200`,
  `technical = 300`.
- Only one verified climb per mountain per calendar month earns points.
- A check-in scores unless the main trail was known closed on that date.
- Point events are immutable and idempotent. Corrections append reversal or
  adjustment events instead of rewriting history.
- Trip Room completion does not silently create check-ins. Every member must
  confirm attendance and satisfy the selected check-in method.

### Privacy and security
- Never expose raw GPS evidence, invite-token digests, email addresses, or
  moderation notes through public API resources.
- Store the least precise location needed. Keep raw GPS evidence for 12 months,
  then reduce it to the verified result.
- Registration requires consent for location and summit evidence under RA 10173.
- Authorization is server-side through policies. Client controls are UX only.
- All HTTP calls use `try/catch`, typed failures, bounded timeouts, and retry
  only idempotent operations.
- Public lists are paginated and select only required fields.

## Feature dependency flow
`Foundation → Offline-first → Onboarding → Authentication → Catalog`

`Catalog → Track Records → Point Ledger → Leaderboards`

`Catalog → What's Next → Trip Rooms → Track Records`

`Catalog → Community Sites` and `Track Records → Trail Twin`

## Definition of done
A feature is complete only when:
- migrations and rollback behavior are verified;
- domain invariants have unit tests;
- endpoints have authorization, validation, pagination, and feature tests;
- Flutter has loading, success, empty, and typed error states;
- offline reads, queued writes, and sync status follow the feature brief;
- analytics avoid sensitive data;
- accessibility and reduced-motion behavior are tested;
- acceptance criteria in its feature brief pass.