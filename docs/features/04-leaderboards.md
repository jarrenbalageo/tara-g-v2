# Leaderboards

## Outcome
Provide transparent monthly rankings in Release 1, with quarterly rankings
later, derived only from immutable point events.

## Domain rules
- Difficulty uses labels, so points map as `minor = 100`, `major = 200`,
  `technical = 300`. The awarded value is frozen at verification.
- A user receives points for at most one verified climb per mountain per month.
  Later climbs that month stay in history with zero points.
- Score a check-in using the trail's dated status on the check-in date.
  Award no points only when the trail was known to be closed on that date.
  If closure on that date is unknown, the check-in still scores.
- Release 1 rankings are monthly only. Regions follow PSGC. A climb counts
  toward the destination's region. A user's home region is optional and is
  not used for scoring.
- Flagged `needs_review` check-ins earn no points.
- Reversals and admin corrections append events linked to the original event.
- Ranking order is score descending, verified count descending, earliest last
  point timestamp ascending, then user ID for deterministic output.
- Snapshots are caches; the point ledger is authoritative.

## API
- `GET /api/v1/leaderboards/{period}?scope=global|region&region=&cursor=`
- `GET /api/v1/leaderboards/{period}/me`
- Admin-only score adjustment endpoint with required reason.

## Implementation slice
- Laravel: point ledger service, period resolver, snapshot queue job, ranking
  query, public leaderboard Resource.
- Flutter: leaderboard Bloc with period/scope filters and current-user anchor.
- Database owner: `database/schema/04-leaderboards.sql`.
- Schema change: `award_month` and a unique award per user, destination, and
  month.

## Failure states
Snapshot building, period unavailable, user unranked, stale cache. Serve the
last completed snapshot with its `generated_at`; never return partial ranks.

## Acceptance criteria
- Manual check-ins produce no point event.
- Reprocessing a verified check-in cannot duplicate score.
- Every displayed total reconciles to ledger entries.
- Public rows expose display name/avatar only, never email or GPS evidence.
- The last completed snapshot remains readable offline and shows `generated_at`.
- A harder destination earns more points than an easier one using the mapping
  above.
- Only one verified climb per mountain per month earns points.
- A verified check-in at a destination known closed on that date earns no
  points and stays in history.
- A verified check-in with unknown closure still scores.
- Changing scoring rules later does not rewrite points already awarded.
- The ranking screen explains the difficulty mapping, monthly cap, and closed
  trail rule.
- Release 1 shows monthly global and regional rankings, with regions from PSGC.
- A check-in is scored using the trail's status on the check-in date.

## Tests
- Unit tests for tie-breaks, uniqueness, reversal, and period boundaries.
- Integration test reconciling snapshots against the point ledger.
- Feature tests for scope filters, pagination, and adjustment authorization.
