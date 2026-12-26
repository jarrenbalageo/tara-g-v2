BEGIN;

CREATE TABLE IF NOT EXISTS saved_destinations (
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    saved_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, destination_id)
);

CREATE TABLE IF NOT EXISTS destination_recommendations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    filter_fingerprint char(64) NOT NULL,
    recommended_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS destination_recommendations_recent
    ON destination_recommendations (user_id, recommended_at DESC, id);

COMMIT;
