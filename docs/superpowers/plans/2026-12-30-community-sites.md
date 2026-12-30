# Community Sites — Implementation Plan

## 1. Laravel API
1. Migration `2026_12_30_000010_create_community_sites_tables.php`:
   - `destination_submissions`, `submission_moderation_events`,
     `submission_verifications` per `database/schema/06-community-sites.sql`.
   - GPX columns: `gpx_path`, `gpx_status`, `gpx_error`, `gpx_distance_m`,
     `gpx_parsed_path geography(LineString, 4326)`.
2. Models: `DestinationSubmission`, `SubmissionModerationEvent`,
   `SubmissionVerification`.
3. Exception: `CommunitySiteDomainException`.
4. Job: `ParseSubmissionGpxJob` (XML `<trkpt>`/`<rtept>` -> PostGIS LineString +
   `ST_Length`).
5. Service: `CommunitySiteService` (300 m `ST_DWithin` duplicate check,
   create/withdraw/verify, admin queue/review/approve/reject with row locking
   and atomic promotion).
6. Controllers: `CommunitySubmissionController`, `AdminSubmissionController`.
7. Routes in `api/routes/api.php`.
8. Feature tests in `api/tests/Feature/CommunitySitesTest.php`:
   - 299 / 300 / 301 m duplicate boundary tests
   - Promotion transaction / concurrency idempotency
   - Submitter & moderator authorization, public catalog isolation
   - Verified visits eligibility (3 unique visits)
   - GPX parsing job (valid + malformed)

## 2. Flutter
1. Feature `mobile/lib/features/community_sites/`:
   - `domain/entities/community_submission.dart`
   - `domain/repositories/community_site_repository.dart`
   - `domain/usecases/community_site_usecases.dart`
   - `data/datasources/community_site_remote_data_source.dart`
   - `data/datasources/community_site_local_data_source.dart` (draft pin/form)
   - `data/repositories/community_site_repository_impl.dart`
   - `presentation/cubit/community_sites_cubit.dart`
   - `presentation/pages/community_submissions_page.dart`
   - `presentation/pages/submit_site_page.dart`
2. Wire DI (`injection.dart`), routes (`app_router.dart`), Catalog AppBar entry
   point (`catalog_list_page.dart`), multipart upload helper in `api_client.dart`,
   and l10n strings (`app_en.arb` + `flutter gen-l10n`).
3. Tests in `mobile/test/features/community_sites/community_sites_test.dart`.

## 3. Verification
- `php artisan test`
- `flutter analyze` and `flutter test`
- Hot restart on emulator and check runtime errors.
