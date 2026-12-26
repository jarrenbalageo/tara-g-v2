-- Flutter offline-first local store. Not applied to PostgreSQL.

CREATE TABLE IF NOT EXISTS cache_entries (
    cache_key TEXT PRIMARY KEY,
    payload TEXT NOT NULL,
    fetched_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS cached_destinations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    difficulty TEXT NOT NULL,
    region TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    elevation_m INTEGER,
    claim_radius_m INTEGER NOT NULL,
    access_status TEXT NOT NULL DEFAULT 'unknown',
    access_status_checked_at TEXT,
    payload TEXT NOT NULL,
    fetched_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS cached_checkins (
    id TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL,
    method TEXT NOT NULL,
    verification_status TEXT NOT NULL,
    logged_at TEXT NOT NULL,
    awarded_points INTEGER NOT NULL DEFAULT 0,
    synchronized INTEGER NOT NULL DEFAULT 1,
    upload_state TEXT NOT NULL DEFAULT 'synced',
    payload TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS cached_saved_destinations (
    destination_id TEXT PRIMARY KEY,
    saved_at TEXT NOT NULL,
    synchronized INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS outbox_mutations (
    id TEXT PRIMARY KEY,
    feature TEXT NOT NULL,
    operation TEXT NOT NULL,
    idempotency_key TEXT NOT NULL UNIQUE,
    payload TEXT NOT NULL,
    synchronized INTEGER NOT NULL DEFAULT 0,
    last_error TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    expires_at TEXT
);

-- Queued GPS evidence stays private on device until upload or 7-day expiry.
CREATE TABLE IF NOT EXISTS queued_gps_evidence (
    idempotency_key TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    accuracy_m REAL NOT NULL,
    gps_fix_at TEXT NOT NULL,
    device_at TEXT NOT NULL,
    is_mock INTEGER NOT NULL DEFAULT 0,
    device_compromised INTEGER NOT NULL DEFAULT 0,
    fix_count INTEGER NOT NULL DEFAULT 1,
    dwell_seconds INTEGER NOT NULL DEFAULT 0,
    upload_state TEXT NOT NULL DEFAULT 'pending_upload',
    expires_at TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS outbox_mutations_pending
    ON outbox_mutations (synchronized, created_at);

CREATE TABLE IF NOT EXISTS onboarding_drafts (
    id TEXT PRIMARY KEY,
    current_step INTEGER NOT NULL,
    categories TEXT NOT NULL,
    difficulties TEXT NOT NULL,
    home_region TEXT,
    completed_locally INTEGER NOT NULL DEFAULT 0,
    updated_at TEXT NOT NULL
);
