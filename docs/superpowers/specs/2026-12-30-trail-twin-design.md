# Trail Twin — Design Spec

## Scope
- **Feature:** Trail Twin (#16) — quarterly activity recaps, deterministic privacy-safe matching from frozen check-in aggregates, share-card rendering queue, and privacy controls.
- **Entry point:** Action on the Track Records screen.
- **Reuses:** `user_profiles.trail_twin_opt_in`, `user_profiles.public_recaps`, `user_blocks`, and `leaderboard_periods` (`kind = 'quarter'`).

## Database
Migration `2026_12_30_000012_create_trail_twin_tables.php` applies `database/schema/07-trail-twin.sql` and adds:
- `quarterly_recaps.share_card_path text`
- `quarterly_recaps.share_card_status text CHECK (share_card_status IS NULL OR share_card_status IN ('pending', 'ready', 'failed'))`

## Domain Rules
1. **Periods:** Closed UTC calendar quarters (`YYYY-Q1`..`YYYY-Q4`). An open or future quarter cannot be snapshotted or matched.
2. **Snapshots:** Freeze per-user `visit_count`, `verified_count`, `total_elevation_m`, `minor_count`, `major_count`, `technical_count`, `activity_days`, and `preferred_regions` from `user_checkins` (joined to `destinations`) with `algorithm_version = 'v1'`.
3. **Exclusions:** Opted-out users (`trail_twin_opt_in = false`), users with `verified_count < 1` (`insufficient_activity`), and blocked pairs (`user_blocks` in either direction) are excluded before scoring.
4. **Deterministic Matching:** Symmetric pair score in `[0, 1]` from difficulty mix similarity, preferred-region Jaccard overlap, elevation similarity, and verified-activity similarity. Pairs are sorted by `(-score, min_user_id, max_user_id)` and greedily assigned so each user gets at most one twin per period and re-runs produce identical pairs.
5. **Recaps:** Immutable, versioned (`payload_version = 'v1'`) JSON payloads containing quarter stats, difficulty mix, top regions, and match summary (display name, avatar, score, shared traits — never GPS coordinates, email, or private trip details). Eligible unmatched users still receive their recap.
6. **Share Cards:** `POST /api/v1/me/recaps/{period}/share` generates an expiring token (stored as SHA-256 `share_token_digest`, 7-day expiry), dispatches `RenderRecapShareCardJob`, and returns the share URL and card status. `GET /api/v1/recaps/share/{token}` serves the privacy-safe payload/card if unexpired and `public_recaps = true`.

## API Endpoints
- `GET /api/v1/me/trail-twin/{period}` (`period` = `YYYY-QN` or `latest`)
- `GET /api/v1/me/recaps/{period}`
- `POST /api/v1/me/recaps/{period}/share`
- `GET /api/v1/recaps/share/{token}` (public, token-gated, checks expiry & `public_recaps`)
- `PATCH /api/v1/me/privacy` (`trail_twin_opt_in`, `public_recaps`)

## Flutter
- `lib/features/trail_twin/` (Clean Architecture, `TrailTwinCubit`).
- Opened from the Track Records AppBar.
- Swipeable recap cards (Quarter summary, Difficulty & regions, Trail Twin reveal), share action, and online-only privacy toggles.
- Offline read: caches last recap + twin payload in `CacheEntries` (`trail_twin:latest`), cleared on sign-out.
