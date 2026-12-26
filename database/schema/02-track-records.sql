BEGIN;

CREATE TABLE IF NOT EXISTS user_checkins (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE RESTRICT,
    trail_id uuid REFERENCES destination_trails(id) ON DELETE SET NULL,
    method text NOT NULL CHECK (method IN ('manual', 'gps')),
    verification_status text NOT NULL
        CHECK (verification_status IN ('not_required', 'pending', 'verified', 'rejected', 'needs_review')),
    logged_at timestamptz NOT NULL,
    verified_at timestamptz,
    uploaded_at timestamptz,
    distance_m numeric(10, 2) CHECK (distance_m >= 0),
    claim_radius_m integer CHECK (claim_radius_m BETWEEN 25 AND 1000),
    awarded_points integer NOT NULL DEFAULT 0 CHECK (awarded_points >= 0),
    idempotency_key uuid NOT NULL,
    rejection_code varchar(80),
    review_reason varchar(80),
    reviewed_at timestamptz,
    reviewed_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (user_id, idempotency_key),
    CHECK (
        (method = 'manual' AND verification_status = 'not_required' AND awarded_points = 0)
        OR method = 'gps'
    ),
    CHECK (
        verification_status <> 'verified'
        OR (method = 'gps' AND verified_at IS NOT NULL AND distance_m IS NOT NULL)
    ),
    CHECK (
        verification_status <> 'needs_review'
        OR awarded_points = 0
    )
);

ALTER TABLE user_checkins ADD COLUMN IF NOT EXISTS trail_id uuid REFERENCES destination_trails(id) ON DELETE SET NULL;
ALTER TABLE user_checkins ADD COLUMN IF NOT EXISTS uploaded_at timestamptz;
ALTER TABLE user_checkins ADD COLUMN IF NOT EXISTS review_reason varchar(80);
ALTER TABLE user_checkins ADD COLUMN IF NOT EXISTS reviewed_at timestamptz;
ALTER TABLE user_checkins ADD COLUMN IF NOT EXISTS reviewed_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE user_checkins DROP CONSTRAINT IF EXISTS user_checkins_verification_status_check;
ALTER TABLE user_checkins
    ADD CONSTRAINT user_checkins_verification_status_check
    CHECK (verification_status IN ('not_required', 'pending', 'verified', 'rejected', 'needs_review'));
ALTER TABLE user_checkins DROP CONSTRAINT IF EXISTS user_checkins_needs_review_points;
ALTER TABLE user_checkins
    ADD CONSTRAINT user_checkins_needs_review_points
    CHECK (verification_status <> 'needs_review' OR awarded_points = 0);

CREATE INDEX IF NOT EXISTS user_checkins_user_history
    ON user_checkins (user_id, logged_at DESC, id)
    WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS user_checkins_destination_verified
    ON user_checkins (destination_id, user_id, logged_at)
    WHERE verification_status = 'verified' AND deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS user_checkins_review_queue
    ON user_checkins (verification_status, uploaded_at)
    WHERE verification_status = 'needs_review' AND deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS checkin_gps_evidence (
    checkin_id uuid PRIMARY KEY REFERENCES user_checkins(id) ON DELETE CASCADE,
    captured_location geography(Point, 4326) NOT NULL,
    accuracy_m numeric(8, 2) NOT NULL CHECK (accuracy_m BETWEEN 0 AND 100),
    captured_at timestamptz NOT NULL,
    device_at timestamptz,
    uploaded_at timestamptz,
    is_mock boolean NOT NULL DEFAULT false,
    device_compromised boolean NOT NULL DEFAULT false,
    fix_count smallint NOT NULL DEFAULT 1 CHECK (fix_count >= 1),
    dwell_seconds integer NOT NULL DEFAULT 0 CHECK (dwell_seconds >= 0),
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (expires_at > created_at)
);

ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS device_at timestamptz;
ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS uploaded_at timestamptz;
ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS is_mock boolean NOT NULL DEFAULT false;
ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS device_compromised boolean NOT NULL DEFAULT false;
ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS fix_count smallint NOT NULL DEFAULT 1;
ALTER TABLE checkin_gps_evidence ADD COLUMN IF NOT EXISTS dwell_seconds integer NOT NULL DEFAULT 0;
ALTER TABLE checkin_gps_evidence DROP CONSTRAINT IF EXISTS checkin_gps_evidence_fix_count_check;
ALTER TABLE checkin_gps_evidence
    ADD CONSTRAINT checkin_gps_evidence_fix_count_check CHECK (fix_count >= 1);
ALTER TABLE checkin_gps_evidence DROP CONSTRAINT IF EXISTS checkin_gps_evidence_dwell_seconds_check;
ALTER TABLE checkin_gps_evidence
    ADD CONSTRAINT checkin_gps_evidence_dwell_seconds_check CHECK (dwell_seconds >= 0);

CREATE INDEX IF NOT EXISTS checkin_gps_evidence_expiry
    ON checkin_gps_evidence (expires_at);

COMMIT;
