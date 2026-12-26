# Destination Catalog

## Outcome
Serve a trustworthy, searchable geospatial catalog populated from OSM and a
curated launch pack.

## Domain rules
- Public APIs return only `verified` destinations.
- OSM identity is `(source, source_ref)`; imports update rather than duplicate.
- A destination has one claim point and zero or more trail geometries/aliases.
- Difficulty stays on the existing plan: `minor`, `major`, or `technical`.
  Do not introduce a 1–9 scale.
- Difficulty, registration, guide, fees, and access status are stored on the
  trail. Launch with one main trail per mountain. Destination `difficulty`
  mirrors the main trail for list filters.
- Access status is `open`, `closed`, or `unknown`, with a source URL and
  last-checked time. If last checked is missing or older than 90 days, public
  status is `unknown`.
- Missing registration, guide, or fees display as `unknown`, never blank.
- Fees are free text.
- OSM re-import updates OSM-owned fields only and never overwrites values
  listed in `curated_fields`.
- Claim radius is 25–1000 m. Default summit radius is about 100 m.
- Destination `region` is a PSGC region: Region I–XIII, CAR, NCR, BARMM, or
  NIR. Region IV is stored as Region IV-A or MIMAROPA.
- Each trail keeps dated status periods: status, from, to, source, and
  checked_at. Scoring uses the status on the check-in date.
- Archiving preserves historical check-in references.

## API
- `GET /api/v1/destinations?bounds=&category=&difficulty=&cursor=`
- `GET /api/v1/destinations/{destination}`
- `POST /api/v1/destinations/{destination}/closure-reports`
- Admin: import, review, enrich, verify, archive, update trail status, and
  review closure reports.

Responses select display fields only. Geometry is simplified for map zoom;
precise internal evidence and import payloads are never returned.

## Implementation slice
- Laravel domain: `DestinationRepository`, search/list use cases, API Resources.
- Data: queued Overpass client, normalizer, upsert service, provenance records.
- Flutter: map/list Cubit, destination detail Bloc. Reads emit cached
  destinations first, then refresh from the API.
- Database owner: `database/schema/01-destination-catalog.sql`.
- Schema change: trail access fields, dated status periods with `effective_to`,
  closure reports, `curated_fields`, nullable trail path, one main trail per
  destination, PSGC `region`, and default `claim_radius_m` 100. Destination
  `base_points` remains unused for scoring.
- Maps use Mapbox on the free tier.

## External request handling
Wrap Overpass requests in `try/catch`; apply timeouts, bounded exponential
retry, rate limits, and per-bounding-box jobs. A failed import leaves the last
verified catalog intact and records the failed run.

## Acceptance criteria
- Importing identical OSM data twice creates no duplicate destination.
- Bounds/category/difficulty filters compose and remain cursor-paginated.
- Only verified records appear publicly.
- Nearby map queries use a GiST index.
- Previously fetched destinations remain readable offline.
- Detail shows difficulty, registration, guide, fees, access status, and last
  checked. Missing values show `unknown`.
- A status not checked for 90 days shows as `unknown`.
- A signed-in user can report a closure. The report queues for admin review
  and does not change public status by itself.
- Each trail keeps dated status periods with status, from, to, source, and
  checked_at.
- A user closure report appears in the admin review queue.
- Difficulty and status live on the trail. Each launch mountain has one main
  trail.
- Re-importing OSM data creates no duplicates and does not overwrite curated
  field values.

## Tests
- Normalizer unit tests for missing elevation, malformed tags, and aliases.
- Repository integration tests for geospatial bounds and public visibility.
- Feature tests for pagination, admin authorization, and safe response fields.
