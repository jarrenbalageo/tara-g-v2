# Database Schema Contract

These files define the executable PostgreSQL/PostGIS design contract. Each
table is owned by one feature file; cross-feature foreign keys point from the
later file to the earlier owner.

## Apply
Requirements: PostgreSQL with permission to install `pgcrypto` and `postgis`.

```bash
createdb summit_schema_check
psql -v ON_ERROR_STOP=1 -d summit_schema_check -f database/schema/schema.sql
psql -v ON_ERROR_STOP=1 -d summit_schema_check -f database/schema/schema.sql
```

The second run verifies that bootstrap DDL is rerunnable. Remove the disposable
database after validation:

```bash
dropdb summit_schema_check
```

## Ownership and order
1. `00-foundation.sql`: identity, profile, privacy.
2. `00-01-onboarding.sql`: onboarding completion and preferences.
3. `00-02-authentication.sql`: Sanctum access tokens, password resets, and
   Google/Apple identities.
4. `01-destination-catalog.sql`: destinations, trails, access status, and
   closure reports.
5. `02-track-records.sql`: check-ins, GPS/device/upload times, and restricted
   GPS evidence.
6. `03-whats-next.sql`: saves and recommendation history.
7. `04-leaderboards.sql`: periods, immutable point ledger, ranking caches.
8. `05-trip-rooms.sql`: rooms, members, add-ons, attendance.
9. `06-community-sites.sql`: submissions and moderation.
10. `07-trail-twin.sql`: frozen profiles, matches, recaps.

## Laravel handoff
- Convert each accepted schema change into an ordered Laravel migration.
- Use Laravel schema APIs for ordinary columns/indexes and `DB::statement`
  only for PostGIS geography, GiST, partial indexes, and checks not supported
  by the active Laravel version.
- Production deploys run migrations. Never edit an already-deployed migration
  or apply these bootstrap files directly to a production database.
- Models use UUID keys, UTC timestamps, explicit casts, guarded sensitive
  fields, API Resources, policies, and selected columns.

## Data boundaries
- `checkin_gps_evidence`, invite digests, moderation reasons, and share-token
  digests, access tokens, and password-reset digests are private and excluded
  from public API Resources.
- Raw GPS evidence is kept 12 months, then reduced to the verified result.
- Destination and submission `region` values are PSGC regions. Region IV is
  stored as `Region IV-A` or `MIMAROPA`.
- Point events and moderation events are append-only at the application layer.
- `jsonb` is limited to immutable, versioned snapshot payloads.
