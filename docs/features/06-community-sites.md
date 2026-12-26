# Community Sites

## Outcome
Expand coverage through moderated submissions without placing untrusted records
in the public destination catalog.

## Domain rules
- Submissions remain separate from `destinations` until approval.
- Reject or flag candidates within 300 m of a matching-category destination or
  active submission; moderators make the final duplicate decision.
- Status flow: `pending → in_review → approved|rejected|withdrawn`.
- Approval creates one destination and permanently links it to the submission.
- Three unique verified visits make a submission eligible for review; they do
  not bypass duplicate, safety, or moderation checks.
- Every moderation action records actor, previous/new status, and reason.
- Submissions may carry difficulty, registration, guide, fees, and access
  status. Those fields stay hidden until approval.

## API
- Submit point/metadata, list own submissions, withdraw pending submission.
- Moderator queue, nearby candidates, request changes, approve, reject.

## Implementation slice
- Laravel: submission use cases, PostGIS duplicate service, moderation policy,
  promotion transaction, optional GPX parsing queue.
- Flutter: pin placement, form Bloc, duplicate warning, submission status.
- Database owner: `database/schema/06-community-sites.sql`.
- Schema change: submissions store difficulty, registration, guide, fees, and
  access status until approval.

## Failure states
Duplicate candidate, invalid geometry, unsupported GPX, moderation conflict,
upload failure. Network/API operations use `try/catch`; failed uploads remain
retryable without duplicating submissions.

## Acceptance criteria
- Unapproved submissions never appear in public destination queries.
- Concurrent approval cannot create two destinations from one submission.
- Nearby checks use geography indexes.
- Moderation history is append-only and admin-only.
- A draft pin may be kept locally. Submitting and moderation stay online-only.
- Unapproved submissions never expose the extra destination fields publicly.

## Tests
- 299/300/301 m duplicate boundary tests.
- Promotion transaction/idempotency tests.
- Authorization tests for submitter and moderator actions.
