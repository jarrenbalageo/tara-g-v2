BEGIN;

CREATE TABLE IF NOT EXISTS destination_import_runs (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source text NOT NULL CHECK (source IN ('osm', 'curated')),
    region_key text NOT NULL,
    status text NOT NULL CHECK (status IN ('running', 'completed', 'failed')),
    source_revision text,
    records_seen integer NOT NULL DEFAULT 0 CHECK (records_seen >= 0),
    records_changed integer NOT NULL DEFAULT 0 CHECK (records_changed >= 0),
    error_message text,
    started_at timestamptz NOT NULL DEFAULT now(),
    finished_at timestamptz
);

CREATE TABLE IF NOT EXISTS destinations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(160) NOT NULL,
    slug varchar(180) NOT NULL,
    category text NOT NULL
        CHECK (category IN ('peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark')),
    difficulty text NOT NULL
        CHECK (difficulty IN ('minor', 'major', 'technical')),
    region varchar(120) NOT NULL
        CHECK (region IN (
            'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
            'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
            'Region VII', 'Region VIII', 'Region IX', 'Region X',
            'Region XI', 'Region XII', 'Region XIII', 'BARMM'
        )),
    province varchar(120),
    municipality varchar(120),
    location geography(Point, 4326) NOT NULL,
    elevation_m integer CHECK (elevation_m BETWEEN -500 AND 9000),
    estimated_duration_minutes integer CHECK (estimated_duration_minutes > 0),
    jump_off_name varchar(160),
    claim_radius_m integer NOT NULL DEFAULT 100
        CHECK (claim_radius_m BETWEEN 25 AND 1000),
    base_points integer NOT NULL DEFAULT 100 CHECK (base_points >= 0),
    source text NOT NULL CHECK (source IN ('osm', 'curated', 'community')),
    source_ref text,
    status text NOT NULL DEFAULT 'seeded'
        CHECK (status IN ('seeded', 'verified', 'archived')),
    curated_fields text[] NOT NULL DEFAULT '{}',
    created_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

ALTER TABLE destinations
    ADD COLUMN IF NOT EXISTS curated_fields text[] NOT NULL DEFAULT '{}';
ALTER TABLE destinations ALTER COLUMN claim_radius_m SET DEFAULT 100;
ALTER TABLE destinations DROP CONSTRAINT IF EXISTS destinations_region_check;
ALTER TABLE destinations
    ADD CONSTRAINT destinations_region_check
    CHECK (region IN (
        'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
        'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
        'Region VII', 'Region VIII', 'Region IX', 'Region X',
        'Region XI', 'Region XII', 'Region XIII', 'BARMM'
    ));

CREATE UNIQUE INDEX IF NOT EXISTS destinations_slug_unique
    ON destinations (slug) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS destinations_source_ref_unique
    ON destinations (source, source_ref)
    WHERE source_ref IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS destinations_location_gist
    ON destinations USING gist (location);
CREATE INDEX IF NOT EXISTS destinations_public_filters
    ON destinations (region, category, difficulty, id)
    WHERE status = 'verified' AND deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS destination_aliases (
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    alias varchar(160) NOT NULL,
    locale varchar(16),
    PRIMARY KEY (destination_id, alias)
);

CREATE TABLE IF NOT EXISTS destination_trails (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    name varchar(160),
    path geography(LineString, 4326),
    distance_m integer CHECK (distance_m > 0),
    source text NOT NULL CHECK (source IN ('osm', 'curated', 'community')),
    source_ref text,
    is_main boolean NOT NULL DEFAULT false,
    difficulty text CHECK (difficulty IN ('minor', 'major', 'technical')),
    access_status text NOT NULL DEFAULT 'unknown'
        CHECK (access_status IN ('open', 'closed', 'unknown')),
    access_status_source_url text,
    access_status_checked_at timestamptz,
    registration_required boolean,
    registration_note text,
    guide_required boolean,
    fees_text text,
    curated_fields text[] NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE destination_trails ALTER COLUMN path DROP NOT NULL;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS is_main boolean NOT NULL DEFAULT false;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS difficulty text;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS access_status text NOT NULL DEFAULT 'unknown';
ALTER TABLE destination_trails DROP CONSTRAINT IF EXISTS destination_trails_difficulty_check;
ALTER TABLE destination_trails
    ADD CONSTRAINT destination_trails_difficulty_check
    CHECK (difficulty IS NULL OR difficulty IN ('minor', 'major', 'technical'));
ALTER TABLE destination_trails DROP CONSTRAINT IF EXISTS destination_trails_access_status_check;
ALTER TABLE destination_trails
    ADD CONSTRAINT destination_trails_access_status_check
    CHECK (access_status IN ('open', 'closed', 'unknown'));
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS access_status_source_url text;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS access_status_checked_at timestamptz;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS registration_required boolean;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS registration_note text;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS guide_required boolean;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS fees_text text;
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS curated_fields text[] NOT NULL DEFAULT '{}';
ALTER TABLE destination_trails ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();

CREATE INDEX IF NOT EXISTS destination_trails_path_gist
    ON destination_trails USING gist (path);
CREATE UNIQUE INDEX IF NOT EXISTS destination_trails_one_main
    ON destination_trails (destination_id)
    WHERE is_main;
CREATE INDEX IF NOT EXISTS destination_trails_access
    ON destination_trails (destination_id, access_status, difficulty);

CREATE TABLE IF NOT EXISTS destination_trail_status_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    trail_id uuid NOT NULL REFERENCES destination_trails(id) ON DELETE CASCADE,
    access_status text NOT NULL CHECK (access_status IN ('open', 'closed', 'unknown')),
    source_url text,
    checked_at timestamptz NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    created_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (effective_to IS NULL OR effective_to >= effective_from)
);

ALTER TABLE destination_trail_status_events
    ADD COLUMN IF NOT EXISTS effective_to date;
ALTER TABLE destination_trail_status_events
    DROP CONSTRAINT IF EXISTS destination_trail_status_events_effective_range;
ALTER TABLE destination_trail_status_events
    ADD CONSTRAINT destination_trail_status_events_effective_range
    CHECK (effective_to IS NULL OR effective_to >= effective_from);

CREATE INDEX IF NOT EXISTS destination_trail_status_events_trail
    ON destination_trail_status_events (trail_id, effective_from DESC, checked_at DESC);

CREATE TABLE IF NOT EXISTS destination_closure_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    trail_id uuid REFERENCES destination_trails(id) ON DELETE SET NULL,
    reported_by_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    note text,
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'reviewed', 'dismissed')),
    created_at timestamptz NOT NULL DEFAULT now(),
    reviewed_at timestamptz,
    reviewed_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS destination_closure_reports_queue
    ON destination_closure_reports (status, created_at)
    WHERE status = 'pending';

CREATE TABLE IF NOT EXISTS destination_import_links (
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    import_run_id uuid NOT NULL REFERENCES destination_import_runs(id) ON DELETE CASCADE,
    PRIMARY KEY (destination_id, import_run_id)
);

COMMIT;
