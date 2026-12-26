BEGIN;

CREATE TABLE IF NOT EXISTS leaderboard_periods (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    kind text NOT NULL CHECK (kind IN ('month', 'quarter')),
    starts_at timestamptz NOT NULL,
    ends_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (kind, starts_at),
    CHECK (ends_at > starts_at)
);

CREATE TABLE IF NOT EXISTS point_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    destination_id uuid REFERENCES destinations(id) ON DELETE RESTRICT,
    checkin_id uuid REFERENCES user_checkins(id) ON DELETE RESTRICT,
    period_id uuid NOT NULL REFERENCES leaderboard_periods(id) ON DELETE RESTRICT,
    award_month date,
    event_type text NOT NULL CHECK (event_type IN ('award', 'reversal', 'adjustment')),
    points integer NOT NULL CHECK (points <> 0),
    reverses_event_id uuid REFERENCES point_events(id) ON DELETE RESTRICT,
    reason text,
    created_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (
        (event_type = 'award' AND points > 0 AND checkin_id IS NOT NULL AND award_month IS NOT NULL)
        OR (event_type = 'reversal' AND points < 0 AND reverses_event_id IS NOT NULL)
        OR event_type = 'adjustment'
    )
);

ALTER TABLE point_events ADD COLUMN IF NOT EXISTS award_month date;

CREATE UNIQUE INDEX IF NOT EXISTS point_events_checkin_award_unique
    ON point_events (checkin_id, period_id)
    WHERE event_type = 'award';
DROP INDEX IF EXISTS point_events_destination_award_unique;
CREATE UNIQUE INDEX IF NOT EXISTS point_events_destination_month_award_unique
    ON point_events (user_id, destination_id, award_month)
    WHERE event_type = 'award';
CREATE UNIQUE INDEX IF NOT EXISTS point_events_reversal_unique
    ON point_events (reverses_event_id)
    WHERE event_type = 'reversal';
CREATE INDEX IF NOT EXISTS point_events_period_user
    ON point_events (period_id, user_id, created_at);

CREATE TABLE IF NOT EXISTS leaderboard_snapshots (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    period_id uuid NOT NULL REFERENCES leaderboard_periods(id) ON DELETE CASCADE,
    scope text NOT NULL CHECK (scope IN ('global', 'region')),
    scope_key text NOT NULL DEFAULT '*',
    status text NOT NULL CHECK (status IN ('building', 'completed', 'failed')),
    generated_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (period_id, scope, scope_key),
    CHECK (
        (scope = 'global' AND scope_key = '*')
        OR (scope = 'region' AND scope_key <> '*')
    )
);

CREATE TABLE IF NOT EXISTS leaderboard_entries (
    snapshot_id uuid NOT NULL REFERENCES leaderboard_snapshots(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rank integer NOT NULL CHECK (rank > 0),
    points integer NOT NULL,
    verified_count integer NOT NULL CHECK (verified_count >= 0),
    last_point_at timestamptz,
    PRIMARY KEY (snapshot_id, user_id),
    UNIQUE (snapshot_id, rank)
);

COMMIT;
