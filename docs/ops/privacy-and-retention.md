# Privacy and retention

taraG handles location and account data under the Philippines Data Privacy Act (RA 10173). Operational rules below apply even before auth and GPS features ship.

## Privacy notice

- Publish a **privacy notice** (URL or in-app document) that covers collection, use, retention, and contact for requests.
- Link the privacy notice **in the app** (settings or legal section) and **in the store listing** once the app is listed.

## GPS evidence retention

- **Raw GPS evidence** (tracks, queued uploads, detailed points used for verification) is kept for **12 months**.
- After 12 months, reduce storage to the **verified result** (e.g. summit/check-in outcome and timestamps needed for leaderboards and history), not full raw traces.
- Apply the same reduction on the server and in local queues where copies exist.

## Deferred to Login and registration

The following are **documented now** but **implemented in Login and registration**:

- **Consent** flows (sign-up, optional marketing, and any sensitive processing)
- **Account deletion** and export of user-held data

Until that slice ships, do not collect credentials or personal sign-in data beyond what foundation identity tables require for future auth.