# Community Sites — Design Spec

## Goal
Expand destination coverage through moderated community submissions without
placing untrusted records in the public destination catalog.

## Scope
In:
- Laravel API: submissions, PostGIS 300 m duplicate detection, verified visits,
  optional GPX upload + queued parsing job, admin moderation queue, append-only
  moderation audit events, and atomic promotion to `destinations` +
  `destination_trails`.
- Flutter: Catalog AppBar entry point to My Submissions, local draft pin/form
  persistence, 300 m duplicate warning, online-only submit with optional `.gpx`
  attachment, and withdraw for pending submissions.

## Domain rules
- Submissions stay separate from `destinations` until approved. Unapproved
  submissions and their extra fields (`difficulty`, `registration_*`,
  `guide_required`, `fees_text`, `access_status*`) never appear in public
  destination queries.
- Matching-category `destinations` (`deleted_at IS NULL`) and active
  `destination_submissions` (`status IN ('pending', 'in_review')`) within 300 m
  (`ST_DWithin` on `geography(Point, 4326)`) are flagged as duplicate candidates.
  Moderators make the final duplicate decision.
- Status flow: `pending -> in_review -> approved | rejected | withdrawn`.
  Submitters may withdraw only while `pending`.
- Three unique verified visits (`submission_verifications`, unique per
  `(submission_id, user_id)`) mark `eligible_for_review: true` without
  bypassing duplicate, safety, or moderation checks.
- Every moderation transition appends to `submission_moderation_events`
  (actor, previous/new status, reason). History is append-only and admin-only.
- Approval locks the submission row (`lockForUpdate()`) inside `DB::transaction`,
  creates one `destinations` row (`source = 'community'`, `status = 'verified'`,
  `base_points` from difficulty: minor 100, major 200, technical 300) and one
  main `destination_trails` row (carrying extra metadata and parsed GPX path if
  present), and permanently links `promoted_destination_id`.
- GPX uploads are validated as XML `.gpx` files, stored on disk, and parsed
  asynchronously by `ParseSubmissionGpxJob` into `gpx_parsed_path`
  (`geography(LineString, 4326)`) and `gpx_distance_m`.

## API endpoints (`/api/v1/...`, `auth:sanctum` + `EnsureAccountIsActive`)
| Method | Path | Who |
| --- | --- | --- |
| GET | `/submissions/nearby` | hiker |
| POST | `/submissions` | hiker |
| GET | `/me/submissions` | hiker |
| GET | `/submissions/{submission}` | submitter or admin |
| POST | `/submissions/{submission}/withdraw` | submitter |
| POST | `/submissions/{submission}/verifications` | hiker |
| GET | `/admin/submissions` | admin |
| GET | `/admin/submissions/{submission}/nearby` | admin |
| GET | `/admin/submissions/{submission}/events` | admin |
| POST | `/admin/submissions/{submission}/review` | admin |
| POST | `/admin/submissions/{submission}/approve` | admin |
| POST | `/admin/submissions/{submission}/reject` | admin |

## Flutter screens
- Entry point: AppBar icon button on `CatalogListPage` -> `CommunitySubmissionsPage`.
- `CommunitySubmissionsPage`: list of own submissions with mono status chips,
  GPX status when attached, withdraw button for `pending`, and "Submit a site"
  action.
- `SubmitSitePage`: pin coordinates (saved locally as a draft in Drift
  `CacheEntries`), live 300 m duplicate warning banner, catalog metadata form,
  optional `.gpx` file picker, and online-only retryable submit.
