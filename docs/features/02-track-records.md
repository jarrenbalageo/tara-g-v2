# Track Records

## Outcome
Let users record history while keeping competitive GPS verification auditable
and separate from manual backfill.

## Domain rules
- `manual` check-ins award zero leaderboard points.
- `verified_gps` requires reported accuracy of 50 m or better, server-computed
  distance within the destination summit radius (about 100 m, configurable per
  destination), and dwell time or at least 2 fixes over 2 minutes or more.
- Reject mock locations. Flag rooted or jailbroken devices for review.
- The server freezes `distance_m`, `claim_radius_m`, and awarded points.
- Replayed writes with the same user/idempotency key return the same result.
- Offline GPS capture stores location, GPS-fix time, and device time locally
  and shows `pending upload`. The queue expires after 7 days.
- The server stores GPS-fix time, device time, and upload time. If upload is
  more than 7 days after capture, mark `needs_review`, award no points, and
  keep the visit in history.
- A time discrepancy is a gap of more than 15 minutes between GPS-fix time
  and device time at capture, or a GPS-fix or device time more than 2 minutes
  after server upload time. Mark `needs_review`, award no points, and keep
  the visit in history.
- Jarren reviews flagged check-ins in one Laravel admin queue with closure
  reports. Approve awards points. Reject awards none and shows the reason to
  the user. An approved late check-in scores in the month of the climb if that
  month's board is not finalized, otherwise in the current month. Target
  review time is under 72 hours.
- Keep raw GPS evidence for 12 months, then reduce it to the verified result.
- Score using the trail's dated status on the check-in date. Unknown still
  scores.
- Users may delete visibility from their profile; audit/point reversals follow
  retention policy rather than silently rewriting the score ledger.

## API
- `POST /api/v1/check-ins/manual`
- `POST /api/v1/check-ins/gps` with location, accuracy, GPS-fix time, device
  time, mock-location flag, device-integrity flag, fix count, dwell seconds,
  and idempotency key.
- `GET /api/v1/me/check-ins` and `GET /api/v1/me/stats`.

## Implementation slice
- Laravel: check-in use cases, validator, PostGIS distance verifier, point event
  dispatch in one transaction, stats query.
- Flutter: permission-aware tracking Bloc, manual-entry flow, records/stats UI.
- GPS updates are reduced before state emission (1% progress or 1–2 seconds).
- Manual check-ins write locally first and sync later. GPS evidence may be
  captured offline, but verification and points wait for the server.
- Database owner: `database/schema/02-track-records.sql`.
- Schema change: `trail_id`, `uploaded_at`, `needs_review`, `review_reason`,
  `reviewed_at`, `reviewed_by_user_id`, and GPS evidence `device_at`,
  `uploaded_at`, `is_mock`, `device_compromised`, `fix_count`, and
  `dwell_seconds`. Local queue stores the same capture flags.

## Failure states
Permission denied, stale reading, poor accuracy, outside radius, duplicate,
offline, destination unavailable. Never claim verification while queued
offline; show it as pending until the server accepts it.

## Acceptance criteria
- Manual history appears in records and never changes a leaderboard score.
- Valid GPS check-in creates exactly one check-in and one point event.
- Invalid accuracy/radius produces a typed rejection without partial writes.
- Public records never expose raw evidence coordinates.
- Cached history remains readable offline. Pending local writes are labeled
  pending until sync succeeds.
- A check-in made offline is saved on device and shows pending upload.
- When connectivity returns, the queued check-in uploads and is verified
  without another user action.
- Duplicate upload still creates exactly one check-in and one point event.
- Failed verification is marked not verified, with a reason, and earns no
  points.
- A check-in uploaded more than 7 days after capture, or with a time
  discrepancy, is flagged for review and earns no points until reviewed.
- A check-in outside the summit radius, with accuracy worse than 50 m, or
  without dwell time or 2 fixes over 2 minutes, is not verified.
- A mock location is rejected. A rooted or jailbroken device is flagged for
  review.
- Approving a flagged check-in awards its points. Rejecting it awards none
  and shows the reason to the user.
- An approved late check-in scores in the month of the climb if that month's
  board is not finalized, otherwise in the current month.
- Queued evidence stays private.

## Tests
- Distance boundary tests at radius−1, radius, and radius+1 meters.
- Transaction/idempotency integration tests.
- Bloc tests for permission, pending, verified, and rejection states.
- Offline capture, retry, duplicate upload, and failed verification tests.
- Time-discrepancy tests at 15 minutes, 15 minutes + 1 second, and a
  future clock 2 minutes after upload.
- Accuracy, dwell, mock-location, and review-decision tests.
