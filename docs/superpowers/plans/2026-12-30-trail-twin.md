# Trail Twin — Implementation Plan

1. **Laravel database & models**
   - Migration `2026_12_30_000012_create_trail_twin_tables.php`
   - Models: `TrailTwinProfileSnapshot`, `TrailTwinMatch`, `TrailTwinMatchMember`, `QuarterlyRecap`
   - Add `LeaderboardPeriod::quarterFor($year, $quarter)` helper

2. **Laravel service, job, controllers & routes**
   - `TrailTwinService`: `generateQuarter`, `getTwin`, `getRecap`, `createShare`, `resolveShare`, `updatePrivacy`
   - `RenderRecapShareCardJob`: renders privacy-safe SVG share card to local storage and marks `share_card_status = 'ready'`
   - `TrailTwinController` + routes in `routes/api.php`
   - Feature tests `tests/Feature/TrailTwinTest.php`: symmetry, deterministic ties, exclusions (opt-out, block, insufficient activity), odd counts, snapshot reconciliation, share token expiry & privacy, offline-safe payload (no GPS/email)

3. **Flutter feature**
   - `domain/entities/trail_twin.dart`, `domain/repositories/trail_twin_repository.dart`, `domain/usecases/trail_twin_usecases.dart`
   - `data/datasources/trail_twin_remote_data_source.dart`, `trail_twin_local_data_source.dart`, `data/repositories/trail_twin_repository_impl.dart`
   - `presentation/cubit/trail_twin_cubit.dart`, `presentation/pages/trail_twin_page.dart`
   - Wire in `injection.dart`, `app_router.dart`, `track_records_page.dart`, `app_en.arb`
   - Widget & repository tests `test/features/trail_twin/trail_twin_test.dart`

4. **Verification**
   - Run `php artisan migrate`, `php artisan test`, `vendor/bin/pint --test`
   - Run `flutter gen-l10n`, `flutter analyze`, `flutter test`, hot restart
