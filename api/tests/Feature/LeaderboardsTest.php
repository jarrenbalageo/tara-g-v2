<?php

namespace Tests\Feature;

use App\Models\Destination;
use App\Models\LeaderboardPeriod;
use App\Models\PointEvent;
use App\Models\User;
use Carbon\CarbonImmutable;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class LeaderboardsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
    }

    private function award(
        User $user,
        Destination $dest,
        LeaderboardPeriod $period,
        int $points,
        CarbonImmutable $createdAt,
    ): PointEvent {
        $event = PointEvent::create([
            'user_id' => $user->id,
            'destination_id' => $dest->id,
            'period_id' => $period->id,
            'award_month' => $period->starts_at->toDateString(),
            'event_type' => 'award',
            'points' => $points,
        ]);
        DB::table('point_events')
            ->where('id', $event->id)
            ->update(['created_at' => $createdAt]);

        return $event->fresh();
    }

    private function makeHiker(string $name, ?string $homeRegion = null, array $attrs = []): User
    {
        $user = User::factory()->create($attrs);
        $user->profile()->create([
            'display_name' => $name,
            'home_region' => $homeRegion,
        ]);

        return $user;
    }

    public function test_global_ranking_respects_tie_breaks_and_privacy(): void
    {
        $period = LeaderboardPeriod::monthFor(CarbonImmutable::parse('2026-12-15T00:00:00Z'));
        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        $batulao = Destination::where('slug', 'mount-batulao')->firstOrFail();
        $apo = Destination::where('slug', 'mount-apo')->firstOrFail();

        $top = $this->makeHiker('Top Hiker', attrs: ['email' => 'top@example.com']);
        $tieMoreClimbs = $this->makeHiker('Two Climbs', attrs: ['email' => 'two@example.com']);
        $tieEarlier = $this->makeHiker('Earlier', attrs: ['email' => 'early@example.com']);
        $tieLater = $this->makeHiker('Later', attrs: ['email' => 'late@example.com']);

        // Top: 300 pts
        $this->award($top, $apo, $period, 300, CarbonImmutable::parse('2026-12-10T08:00:00Z'));
        // Two climbs: 200 pts (2 verified climbs) beats single 200 pt climb
        $this->award($tieMoreClimbs, $batulao, $period, 100, CarbonImmutable::parse('2026-12-09T08:00:00Z'));
        $this->award($tieMoreClimbs, $pulag, $period, 100, CarbonImmutable::parse('2026-12-12T08:00:00Z'));
        // Earlier vs Later: both 200 pts, 1 climb; earlier timestamp wins
        $this->award($tieEarlier, $pulag, $period, 200, CarbonImmutable::parse('2026-12-05T08:00:00Z'));
        $this->award($tieLater, $pulag, $period, 200, CarbonImmutable::parse('2026-12-06T08:00:00Z'));

        Sanctum::actingAs($top);

        $response = $this->getJson('/api/v1/leaderboards/2026-12?scope=global');
        $response->assertOk();
        $rows = $response->json('data');

        $this->assertSame(['Top Hiker', 'Two Climbs', 'Earlier', 'Later'], array_column($rows, 'display_name'));
        $this->assertSame([1, 2, 3, 4], array_column($rows, 'rank'));
        $this->assertArrayNotHasKey('email', $rows[0]);
        $this->assertArrayNotHasKey('latitude', $rows[0]);
        $this->assertNotNull($response->json('meta.generated_at'));
    }

    public function test_regional_scope_uses_destination_region_not_user_home_region(): void
    {
        $period = LeaderboardPeriod::monthFor(CarbonImmutable::parse('2026-12-15T00:00:00Z'));
        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail(); // CAR
        $apo = Destination::where('slug', 'mount-apo')->firstOrFail(); // Region XI

        $hiker = $this->makeHiker('NCR Hiker', 'NCR');
        $this->award($hiker, $pulag, $period, 200, CarbonImmutable::parse('2026-12-10T08:00:00Z'));
        $this->award($hiker, $apo, $period, 300, CarbonImmutable::parse('2026-12-11T08:00:00Z'));

        Sanctum::actingAs($hiker);

        $car = $this->getJson('/api/v1/leaderboards/2026-12?scope=region&region=CAR')->assertOk();
        $this->assertCount(1, $car->json('data'));
        $this->assertSame(200, $car->json('data.0.points'));

        $ncr = $this->getJson('/api/v1/leaderboards/2026-12?scope=region&region=NCR')->assertOk();
        $this->assertCount(0, $ncr->json('data'));
    }

    public function test_me_endpoint_returns_rank_unranked_and_best_previous_month(): void
    {
        $nov = LeaderboardPeriod::monthFor(CarbonImmutable::parse('2026-11-10T00:00:00Z'));
        $dec = LeaderboardPeriod::monthFor(CarbonImmutable::parse('2026-12-10T00:00:00Z'));
        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        $apo = Destination::where('slug', 'mount-apo')->firstOrFail();

        $hiker = User::factory()->create();
        $unranked = User::factory()->create();

        $this->award($hiker, $apo, $nov, 300, CarbonImmutable::parse('2026-11-10T08:00:00Z'));
        $this->award($hiker, $pulag, $dec, 200, CarbonImmutable::parse('2026-12-10T08:00:00Z'));

        Sanctum::actingAs($hiker);
        $this->getJson('/api/v1/leaderboards/2026-12/me')
            ->assertOk()
            ->assertJsonPath('data.rank', 1)
            ->assertJsonPath('data.points', 200)
            ->assertJsonPath('data.best_previous_month_points', 300);

        Sanctum::actingAs($unranked);
        $this->getJson('/api/v1/leaderboards/2026-12/me')
            ->assertOk()
            ->assertJsonPath('data.rank', null)
            ->assertJsonPath('data.points', 0);
    }

    public function test_pagination_and_admin_adjustment_authorization(): void
    {
        $period = LeaderboardPeriod::monthFor(CarbonImmutable::parse('2026-12-15T00:00:00Z'));
        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        $u1 = $this->makeHiker('A');
        $u2 = $this->makeHiker('B');
        $admin = $this->makeHiker('Admin', attrs: ['is_admin' => true]);

        $this->award($u1, $pulag, $period, 200, CarbonImmutable::parse('2026-12-01T08:00:00Z'));
        $this->award($u2, $pulag, $period, 100, CarbonImmutable::parse('2026-12-02T08:00:00Z'));

        Sanctum::actingAs($u1);
        $page1 = $this->getJson('/api/v1/leaderboards/2026-12?limit=1')->assertOk();
        $this->assertSame('A', $page1->json('data.0.display_name'));
        $cursor = $page1->json('meta.next_cursor');
        $this->assertSame('1', $cursor);

        $page2 = $this->getJson("/api/v1/leaderboards/2026-12?limit=1&cursor={$cursor}")->assertOk();
        $this->assertSame('B', $page2->json('data.0.display_name'));
        $this->assertNull($page2->json('meta.next_cursor'));

        // Non-admin cannot adjust
        $this->postJson('/api/v1/admin/leaderboards/adjustments', [
            'user_id' => $u2->id,
            'period' => '2026-12',
            'points' => 150,
            'reason' => 'Manual fix',
        ])->assertForbidden();

        // Admin adjustment updates ranking
        Sanctum::actingAs($admin);
        $this->postJson('/api/v1/admin/leaderboards/adjustments', [
            'user_id' => $u2->id,
            'period' => '2026-12',
            'points' => 150,
            'reason' => 'Verified offline appeal',
        ])->assertCreated();

        $after = $this->getJson('/api/v1/leaderboards/2026-12')->assertOk();
        $this->assertSame('B', $after->json('data.0.display_name'));
        $this->assertSame(250, $after->json('data.0.points'));
    }
}
