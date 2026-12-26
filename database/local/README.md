# Local Offline Store

This is the Flutter client SQLite/Drift contract. It is not the Laravel
PostgreSQL schema.

Repositories read and write these tables. Sync uses `outbox_mutations`.

## Apply
Create the Drift database from `schema.sql` during app startup. Keep this file
aligned with generated Drift tables.

## Rules
- Cache only fields the UI needs.
- Do not store access tokens, password-reset tokens, or raw invite tokens here.
- GPS evidence may be stored locally until sync, then deleted after the server
  accepts or rejects the check-in.
- Queued GPS check-ins show `pending upload` and expire after 7 days.
- `queued_gps_evidence` holds private coordinates, GPS-fix time, device
  time, mock-location flag, device-integrity flag, fix count, and dwell
  seconds until upload or expiry.
- `synchronized = 0` means the outbox still needs to push the mutation.
