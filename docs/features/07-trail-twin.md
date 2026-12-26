# Trail Twin

## Outcome
Create reproducible quarterly activity recaps and privacy-safe user matches from
frozen check-in aggregates.

## Domain rules
- Periods are calendar quarters in UTC and are processed only after closing.
- Profiles freeze visit count, verified count, elevation, difficulty mix,
  preferred regions, and pace/frequency signals with an algorithm version.
- Matching excludes opted-out, blocked, and insufficient-activity users.
- Each user receives at most one twin per period; pair IDs are canonicalized.
- Match score and explanation are stored so results are reproducible.
- Recap payloads are immutable, versioned, and contain no exact GPS points.

## API
- `GET /api/v1/me/trail-twin/{period}`
- `GET /api/v1/me/recaps/{period}`
- `PATCH /api/v1/me/privacy` for matching/share preferences.

## Implementation slice
- Laravel: quarterly snapshot job, deterministic matcher, recap builder,
  privacy policies, share-card render job.
- Flutter: recap Bloc, swipeable cards, match reveal, share/opt-out controls.
- Database owner: `database/schema/07-trail-twin.sql`.

## Failure states
Insufficient activity, opted out, unmatched, job pending/failed, expired share.
An unmatched user still receives their own recap when eligible.

## Acceptance criteria
- Re-running the same algorithm/version produces the same pairs.
- A user is not assigned twice in a period.
- Opted-out users are absent before candidate scoring.
- Shared recaps omit private profile and location data.
- The last recap remains readable offline. Privacy changes stay online-only.

## Tests
- Matcher tests for symmetry, deterministic ties, exclusions, and odd counts.
- Snapshot reconciliation tests against eligible check-ins.
- Feature tests for privacy and share authorization.
