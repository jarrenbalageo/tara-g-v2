<?php

namespace Tests\Feature;

use App\Models\PointEvent;
use App\Models\User;
use App\Models\UserCheckin;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TrackRecordsTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
        $this->user = User::factory()->create();
        Sanctum::actingAs($this->user);
    }

    public function test_manual_visit_never_scores(): void
    {
        $response = $this->postJson('/api/v1/check-ins/manual', [
            'destination_id' => $this->destinationId('mount-pulag'),
            'logged_at' => now()->subHour()->toIso8601String(),
            'idempotency_key' => (string) Str::uuid(),
        ])->assertCreated()
            ->assertJsonPath('data.method', 'manual')
            ->assertJsonPath('data.verification_status', 'not_required')
            ->assertJsonPath('data.awarded_points', 0);

        $this->assertSame(0, PointEvent::count());
        $this->assertNotNull($response->json('data.id'));
    }

    public function test_verified_gps_at_summit_awards_major_points_once(): void
    {
        $payload = $this->gpsPayload();

        $this->postJson('/api/v1/check-ins/gps', $payload)
            ->assertCreated()
            ->assertJsonPath('data.verification_status', 'verified')
            ->assertJsonPath('data.awarded_points', 200);

        $this->assertSame(1, PointEvent::where('event_type', 'award')->count());
    }

    public function test_gps_near_summit_verifies_but_outside_radius_rejects(): void
    {
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['meters' => 50]))
            ->assertCreated()
            ->assertJsonPath('data.verification_status', 'verified');

        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['meters' => 150]))
            ->assertCreated()
            ->assertJsonPath('data.verification_status', 'rejected')
            ->assertJsonPath('data.rejection_code', 'outside_radius')
            ->assertJsonPath('data.awarded_points', 0);
    }

    public function test_poor_accuracy_mock_and_insufficient_dwell_reject(): void
    {
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['accuracy_m' => 51]))
            ->assertJsonPath('data.rejection_code', 'poor_accuracy');
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['is_mock' => true]))
            ->assertJsonPath('data.rejection_code', 'mock_location');
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['fix_count' => 1, 'dwell_seconds' => 0]))
            ->assertJsonPath('data.rejection_code', 'insufficient_dwell');
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['fix_count' => 1, 'dwell_seconds' => 120]))
            ->assertJsonPath('data.verification_status', 'verified');
    }

    public function test_time_rules_flag_needs_review(): void
    {
        // Exactly 15 minutes apart still verifies.
        $fix = now()->subMinutes(20);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->copy()->addMinutes(15)->toIso8601String(),
            'logged_at' => $fix->toIso8601String(),
        ]))->assertJsonPath('data.verification_status', 'verified');

        // 15 minutes + 1 second flags review.
        $fix = now()->subMinutes(20);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->copy()->addMinutes(15)->addSecond()->toIso8601String(),
            'logged_at' => $fix->toIso8601String(),
        ]))->assertJsonPath('data.verification_status', 'needs_review')
            ->assertJsonPath('data.review_reason', 'time_discrepancy');

        // Future clock beyond upload + 2 minutes flags review.
        $future = now()->addMinutes(3);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $future->toIso8601String(),
            'device_at' => $future->toIso8601String(),
            'logged_at' => $future->toIso8601String(),
        ]))->assertJsonPath('data.verification_status', 'needs_review')
            ->assertJsonPath('data.review_reason', 'time_discrepancy');

        // More than 7 days late flags review.
        $late = now()->subDays(8);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $late->toIso8601String(),
            'device_at' => $late->toIso8601String(),
            'logged_at' => $late->toIso8601String(),
        ]))->assertJsonPath('data.verification_status', 'needs_review')
            ->assertJsonPath('data.review_reason', 'late_upload');

        // Rooted/jailbroken flags review instead of rejecting.
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['device_compromised' => true]))
            ->assertJsonPath('data.verification_status', 'needs_review')
            ->assertJsonPath('data.review_reason', 'device_compromised')
            ->assertJsonPath('data.awarded_points', 0);
    }

    public function test_replayed_idempotency_key_returns_same_checkin_without_duplicate_points(): void
    {
        $payload = $this->gpsPayload();

        $first = $this->postJson('/api/v1/check-ins/gps', $payload)->assertCreated();
        $second = $this->postJson('/api/v1/check-ins/gps', $payload)->assertCreated();

        $this->assertSame($first->json('data.id'), $second->json('data.id'));
        $this->assertSame(1, UserCheckin::count());
        $this->assertSame(1, PointEvent::where('event_type', 'award')->count());
    }

    public function test_monthly_repeat_scores_zero_then_scores_again_next_month(): void
    {
        $fix = now()->subMinutes(5);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->toIso8601String(),
            'logged_at' => $fix->toIso8601String(),
        ]))->assertJsonPath('data.awarded_points', 200);

        $fix = now()->subMinutes(4);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->toIso8601String(),
            'logged_at' => $fix->toIso8601String(),
        ]))->assertJsonPath('data.verification_status', 'verified')
            ->assertJsonPath('data.awarded_points', 0)
            ->assertJsonPath('data.rejection_code', 'monthly_repeat');

        $fix = now()->subMinutes(3);
        $nextMonth = now()->addMonthNoOverflow()->startOfMonth()->addDays(2);
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload([
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->toIso8601String(),
            'logged_at' => $nextMonth->toIso8601String(),
        ]))->assertJsonPath('data.awarded_points', 200);
    }

    public function test_closed_trail_verifies_with_zero_points(): void
    {
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['slug' => 'mount-batulao']))
            ->assertCreated()
            ->assertJsonPath('data.verification_status', 'verified')
            ->assertJsonPath('data.awarded_points', 0)
            ->assertJsonPath('data.rejection_code', 'closed_trail');
    }

    public function test_admin_approve_awards_and_reject_sets_reason(): void
    {
        $flagged = $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['device_compromised' => true]))
            ->json('data.id');
        $rejected = $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['device_compromised' => true]))
            ->json('data.id');

        $admin = User::factory()->create();
        DB::table('users')->where('id', $admin->id)->update(['is_admin' => true]);
        Sanctum::actingAs($admin->fresh());

        $this->postJson("/api/v1/admin/check-ins/{$flagged}/approve")
            ->assertOk()
            ->assertJsonPath('data.verification_status', 'verified')
            ->assertJsonPath('data.awarded_points', 200);

        $this->postJson("/api/v1/admin/check-ins/{$rejected}/reject", ['reason' => 'blurry evidence'])
            ->assertOk()
            ->assertJsonPath('data.verification_status', 'rejected')
            ->assertJsonPath('data.review_reason', 'blurry evidence');
    }

    public function test_non_admin_cannot_review(): void
    {
        $flagged = $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload(['device_compromised' => true]))
            ->json('data.id');

        $this->postJson("/api/v1/admin/check-ins/{$flagged}/approve")->assertForbidden();
    }

    public function test_my_checkins_and_stats_never_expose_raw_coordinates(): void
    {
        $this->postJson('/api/v1/check-ins/manual', [
            'destination_id' => $this->destinationId('mount-pulag'),
            'logged_at' => now()->subMinutes(10)->toIso8601String(),
            'idempotency_key' => (string) Str::uuid(),
        ])->assertCreated();
        $this->postJson('/api/v1/check-ins/gps', $this->gpsPayload())->assertCreated();

        $response = $this->getJson('/api/v1/me/check-ins')->assertOk()
            ->assertJsonPath('data.0.method', 'gps')
            ->assertJsonMissingPath('data.0.latitude')
            ->assertJsonMissingPath('data.0.longitude');

        $this->assertStringNotContainsString('"latitude"', $response->getContent());
        $this->assertStringNotContainsString('"longitude"', $response->getContent());

        $this->getJson('/api/v1/me/stats')->assertOk()
            ->assertJsonPath('data.verified_count', 1)
            ->assertJsonPath('data.manual_count', 1)
            ->assertJsonPath('data.current_month_points', 200)
            ->assertJsonPath('data.total_points', 200);
    }

    /**
     * @param  array<string, mixed>  $overrides
     * @return array<string, mixed>
     */
    private function gpsPayload(array $overrides = []): array
    {
        $slug = $overrides['slug'] ?? 'mount-pulag';
        unset($overrides['slug']);
        [$lat, $lng] = $this->destinationLatLng($slug);
        $meters = $overrides['meters'] ?? 0;
        unset($overrides['meters']);
        $fix = now()->subMinutes(5);

        return array_merge([
            'destination_id' => $this->destinationId($slug),
            'latitude' => $lat + ($meters / 111320),
            'longitude' => $lng,
            'accuracy_m' => 20,
            'gps_fix_at' => $fix->toIso8601String(),
            'device_at' => $fix->toIso8601String(),
            'logged_at' => $fix->toIso8601String(),
            'is_mock' => false,
            'device_compromised' => false,
            'fix_count' => 2,
            'dwell_seconds' => 120,
            'idempotency_key' => (string) Str::uuid(),
        ], $overrides);
    }

    private function destinationId(string $slug): string
    {
        return (string) DB::table('destinations')->where('slug', $slug)->value('id');
    }

    /**
     * @return array{0: float, 1: float}
     */
    private function destinationLatLng(string $slug): array
    {
        $row = DB::selectOne(
            'SELECT ST_Y(location::geometry) AS latitude, ST_X(location::geometry) AS longitude FROM destinations WHERE slug = ?',
            [$slug],
        );

        return [(float) $row->latitude, (float) $row->longitude];
    }
}
