BEGIN;

CREATE TABLE IF NOT EXISTS trip_rooms (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    host_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    destination_id uuid NOT NULL REFERENCES destinations(id) ON DELETE RESTRICT,
    title varchar(120) NOT NULL,
    target_at timestamptz NOT NULL,
    max_slots smallint NOT NULL CHECK (max_slots BETWEEN 2 AND 100),
    status text NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'locked', 'completed', 'cancelled')),
    invite_token_digest bytea NOT NULL UNIQUE,
    invite_expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    cancelled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (invite_expires_at > created_at),
    CHECK ((status = 'completed') = (completed_at IS NOT NULL)),
    CHECK ((status = 'cancelled') = (cancelled_at IS NOT NULL))
);

CREATE INDEX IF NOT EXISTS trip_rooms_host_status
    ON trip_rooms (host_user_id, status, target_at);

CREATE TABLE IF NOT EXISTS trip_room_members (
    room_id uuid NOT NULL REFERENCES trip_rooms(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role text NOT NULL DEFAULT 'member' CHECK (role IN ('host', 'member')),
    status text NOT NULL DEFAULT 'joined' CHECK (status IN ('joined', 'left', 'removed')),
    joined_at timestamptz NOT NULL DEFAULT now(),
    left_at timestamptz,
    PRIMARY KEY (room_id, user_id)
);

CREATE UNIQUE INDEX IF NOT EXISTS trip_room_single_host
    ON trip_room_members (room_id)
    WHERE role = 'host' AND status = 'joined';

CREATE TABLE IF NOT EXISTS trip_room_addons (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id uuid NOT NULL REFERENCES trip_rooms(id) ON DELETE CASCADE,
    name varchar(80) NOT NULL,
    capacity integer CHECK (capacity > 0),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (room_id, name),
    UNIQUE (id, room_id)
);

CREATE TABLE IF NOT EXISTS trip_room_member_addons (
    addon_id uuid NOT NULL,
    room_id uuid NOT NULL,
    user_id uuid NOT NULL,
    selected_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (addon_id, user_id),
    FOREIGN KEY (addon_id, room_id)
        REFERENCES trip_room_addons(id, room_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id, user_id)
        REFERENCES trip_room_members(room_id, user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS trip_room_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id uuid NOT NULL REFERENCES trip_rooms(id) ON DELETE CASCADE,
    reporter_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    reported_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    reason text NOT NULL,
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'reviewed', 'dismissed')),
    created_at timestamptz NOT NULL DEFAULT now(),
    reviewed_at timestamptz,
    reviewed_by_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    CHECK (reporter_user_id <> reported_user_id)
);

CREATE INDEX IF NOT EXISTS trip_room_reports_queue
    ON trip_room_reports (status, created_at)
    WHERE status = 'pending';

CREATE TABLE IF NOT EXISTS trip_room_attendance (
    room_id uuid NOT NULL,
    user_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('pending', 'attended', 'absent')),
    confirmed_at timestamptz,
    checkin_id uuid UNIQUE REFERENCES user_checkins(id) ON DELETE SET NULL,
    PRIMARY KEY (room_id, user_id),
    FOREIGN KEY (room_id, user_id)
        REFERENCES trip_room_members(room_id, user_id) ON DELETE CASCADE
);

COMMIT;
