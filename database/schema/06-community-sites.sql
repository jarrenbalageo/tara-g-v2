BEGIN;

CREATE TABLE IF NOT EXISTS destination_submissions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    submitted_by_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    name varchar(160) NOT NULL,
    category text NOT NULL
        CHECK (category IN ('peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark')),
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
    notes text,
    difficulty text CHECK (difficulty IN ('minor', 'major', 'technical')),
    registration_required boolean,
    registration_note text,
    guide_required boolean,
    fees_text text,
    access_status text CHECK (access_status IN ('open', 'closed', 'unknown')),
    access_status_source_url text,
    access_status_checked_at timestamptz,
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_review', 'approved', 'rejected', 'withdrawn')),
    possible_duplicate_destination_id uuid REFERENCES destinations(id) ON DELETE SET NULL,
    promoted_destination_id uuid UNIQUE REFERENCES destinations(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    decided_at timestamptz,
    CHECK ((status = 'approved') = (promoted_destination_id IS NOT NULL))
);

ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS difficulty text;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS registration_required boolean;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS registration_note text;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS guide_required boolean;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS fees_text text;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS access_status text;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS access_status_source_url text;
ALTER TABLE destination_submissions ADD COLUMN IF NOT EXISTS access_status_checked_at timestamptz;
ALTER TABLE destination_submissions DROP CONSTRAINT IF EXISTS destination_submissions_difficulty_check;
ALTER TABLE destination_submissions
    ADD CONSTRAINT destination_submissions_difficulty_check
    CHECK (difficulty IS NULL OR difficulty IN ('minor', 'major', 'technical'));
ALTER TABLE destination_submissions DROP CONSTRAINT IF EXISTS destination_submissions_region_check;
ALTER TABLE destination_submissions
    ADD CONSTRAINT destination_submissions_region_check
    CHECK (region IN (
        'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
        'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
        'Region VII', 'Region VIII', 'Region IX', 'Region X',
        'Region XI', 'Region XII', 'Region XIII', 'BARMM'
    ));
ALTER TABLE destination_submissions DROP CONSTRAINT IF EXISTS destination_submissions_access_status_check;
ALTER TABLE destination_submissions
    ADD CONSTRAINT destination_submissions_access_status_check
    CHECK (access_status IS NULL OR access_status IN ('open', 'closed', 'unknown'));

CREATE INDEX IF NOT EXISTS destination_submissions_location_gist
    ON destination_submissions USING gist (location);
CREATE INDEX IF NOT EXISTS destination_submissions_moderation_queue
    ON destination_submissions (status, created_at)
    WHERE status IN ('pending', 'in_review');

CREATE TABLE IF NOT EXISTS submission_moderation_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    submission_id uuid NOT NULL REFERENCES destination_submissions(id) ON DELETE CASCADE,
    actor_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    from_status text,
    to_status text NOT NULL
        CHECK (to_status IN ('pending', 'in_review', 'approved', 'rejected', 'withdrawn')),
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS submission_moderation_events_history
    ON submission_moderation_events (submission_id, created_at, id);

CREATE TABLE IF NOT EXISTS submission_verifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    submission_id uuid NOT NULL REFERENCES destination_submissions(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    captured_location geography(Point, 4326) NOT NULL,
    accuracy_m numeric(8, 2) NOT NULL CHECK (accuracy_m BETWEEN 0 AND 100),
    distance_m numeric(10, 2) NOT NULL CHECK (distance_m >= 0),
    verified_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (submission_id, user_id)
);

COMMIT;
