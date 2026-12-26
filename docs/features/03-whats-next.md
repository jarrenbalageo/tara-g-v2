# What's Next

## Outcome
Return one explainable random destination from user-selected constraints, then
allow saving it or opening a Trip Room.

## Domain rules
- Eligibility is deterministic filtering: verified, not archived, main-trail
  access status not `closed`, matching category/difficulty/region/distance
  and optional budget metadata.
- Difficulty uses the existing `minor` / `major` / `technical` plan. A
  difficulty filter returns only destinations whose main trail is in the
  chosen set.
- Random selection occurs only after eligibility; never fake randomness in UI.
- Exclude the last 20 recommendations for the user when alternatives exist.
- An empty eligible set returns suggestions for relaxing filters.
- Saving is idempotent per user/destination.

## API
- `POST /api/v1/discovery/pick`
- `PUT /api/v1/me/saved-destinations/{destination}`
- `DELETE /api/v1/me/saved-destinations/{destination}`
- `GET /api/v1/me/saved-destinations`

## Implementation slice
- Laravel: filter value object, eligible query, random picker, history recorder.
- Flutter: filter sheet, result Bloc, saved destinations, Trip Room handoff.
- Compass animation runs while loading and snaps only after a successful result.
- Database owner: `database/schema/03-whats-next.sql`.
- No schema change. Closed-trail exclusion reads catalog trail status.

## Failure states
No match, offline, timeout, stale destination, save conflict. Retrying a pick
creates a new request; retrying a save must not duplicate data.

## Acceptance criteria
- Every result satisfies all submitted filters.
- What's Next never returns a destination whose main trail is `closed`.
- What's Next shows unknown trails with a "status not recently checked" label.
- A difficulty filter returns only destinations in the chosen difficulty set.
- Recent results are avoided when another eligible destination exists.
- Empty results identify removable constraints without broad helper copy.
- A selected result can seed Trip Room creation with its destination ID.
- The last result and saved destinations remain readable offline. Saving queues
  locally; picking a new destination stays online-only.

## Tests
- Property tests that picked records belong to the eligible set.
- Repository tests for recent exclusion and single-candidate fallback.
- Bloc tests for loading, empty, result, saved, and typed failure states.
