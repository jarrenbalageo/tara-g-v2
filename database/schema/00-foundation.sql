BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS users (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email text,
    password_hash text,
    status text NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'suspended', 'deleted')),
    email_verified_at timestamptz,
    location_evidence_consent_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK (
        password_hash IS NULL
        OR (email IS NOT NULL AND password_hash IS NOT NULL)
    )
);

ALTER TABLE users ALTER COLUMN email DROP NOT NULL;
ALTER TABLE users ALTER COLUMN password_hash DROP NOT NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS location_evidence_consent_at timestamptz;

DROP INDEX IF EXISTS users_email_unique;
CREATE UNIQUE INDEX users_email_unique
    ON users (lower(email))
    WHERE deleted_at IS NULL AND email IS NOT NULL;

CREATE TABLE IF NOT EXISTS user_profiles (
    user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    display_name varchar(80) NOT NULL,
    avatar_url text,
    home_region varchar(120)
        CHECK (
            home_region IS NULL OR home_region IN (
                'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
                'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
                'Region VII', 'Region VIII', 'Region IX', 'Region X',
                'Region XI', 'Region XII', 'Region XIII', 'BARMM'
            )
        ),
    trail_twin_opt_in boolean NOT NULL DEFAULT true,
    public_recaps boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE user_profiles DROP CONSTRAINT IF EXISTS user_profiles_home_region_check;
ALTER TABLE user_profiles
    ADD CONSTRAINT user_profiles_home_region_check
    CHECK (
        home_region IS NULL OR home_region IN (
            'NCR', 'CAR', 'Region I', 'Region II', 'Region III',
            'Region IV-A', 'MIMAROPA', 'Region V', 'Region VI', 'NIR',
            'Region VII', 'Region VIII', 'Region IX', 'Region X',
            'Region XI', 'Region XII', 'Region XIII', 'BARMM'
        )
    );

CREATE TABLE IF NOT EXISTS user_blocks (
    blocker_user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blocked_user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (blocker_user_id, blocked_user_id),
    CHECK (blocker_user_id <> blocked_user_id)
);

COMMIT;
