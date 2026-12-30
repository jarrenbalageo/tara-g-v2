<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public $withinTransaction = false;

    public function up(): void
    {
        DB::unprepared(<<<'SQL'
BEGIN;

CREATE TABLE IF NOT EXISTS trail_twin_profile_snapshots (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    period_id uuid NOT NULL REFERENCES leaderboard_periods(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    algorithm_version varchar(40) NOT NULL,
    visit_count integer NOT NULL CHECK (visit_count >= 0),
    verified_count integer NOT NULL CHECK (verified_count >= 0),
    total_elevation_m bigint NOT NULL CHECK (total_elevation_m >= 0),
    minor_count integer NOT NULL DEFAULT 0 CHECK (minor_count >= 0),
    major_count integer NOT NULL DEFAULT 0 CHECK (major_count >= 0),
    technical_count integer NOT NULL DEFAULT 0 CHECK (technical_count >= 0),
    activity_days integer NOT NULL CHECK (activity_days >= 0),
    preferred_regions jsonb NOT NULL DEFAULT '[]'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (period_id, user_id, algorithm_version),
    CHECK (verified_count <= visit_count),
    CHECK (jsonb_typeof(preferred_regions) = 'array')
);

CREATE TABLE IF NOT EXISTS trail_twin_matches (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    period_id uuid NOT NULL REFERENCES leaderboard_periods(id) ON DELETE CASCADE,
    algorithm_version varchar(40) NOT NULL,
    match_score numeric(6, 5) NOT NULL CHECK (match_score BETWEEN 0 AND 1),
    explanation jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (id, period_id),
    CHECK (jsonb_typeof(explanation) = 'object')
);

CREATE TABLE IF NOT EXISTS trail_twin_match_members (
    match_id uuid NOT NULL,
    period_id uuid NOT NULL,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (match_id, user_id),
    UNIQUE (period_id, user_id),
    FOREIGN KEY (match_id, period_id)
        REFERENCES trail_twin_matches(id, period_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS quarterly_recaps (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    period_id uuid NOT NULL REFERENCES leaderboard_periods(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    payload_version varchar(40) NOT NULL,
    payload jsonb NOT NULL,
    share_token_digest bytea UNIQUE,
    share_expires_at timestamptz,
    share_card_path text,
    share_card_status text CHECK (share_card_status IS NULL OR share_card_status IN ('pending', 'ready', 'failed')),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (period_id, user_id, payload_version),
    CHECK (jsonb_typeof(payload) = 'object'),
    CHECK (share_token_digest IS NOT NULL OR share_expires_at IS NULL)
);

COMMIT;
SQL);
    }

    public function down(): void
    {
        Schema::dropIfExists('quarterly_recaps');
        Schema::dropIfExists('trail_twin_match_members');
        Schema::dropIfExists('trail_twin_matches');
        Schema::dropIfExists('trail_twin_profile_snapshots');
    }
};
