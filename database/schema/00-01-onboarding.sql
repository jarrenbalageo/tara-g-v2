BEGIN;

CREATE TABLE IF NOT EXISTS user_onboarding_states (
    user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    current_step smallint NOT NULL DEFAULT 1 CHECK (current_step BETWEEN 1 AND 4),
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_category_preferences (
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category text NOT NULL
        CHECK (category IN ('peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark')),
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, category)
);

CREATE TABLE IF NOT EXISTS user_difficulty_preferences (
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    difficulty text NOT NULL CHECK (difficulty IN ('minor', 'major', 'technical')),
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, difficulty)
);

COMMIT;
