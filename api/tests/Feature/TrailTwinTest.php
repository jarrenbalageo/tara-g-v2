<?php

namespace Tests\Feature;

use App\Jobs\RenderRecapShareCardJob;
use App\Models\Destination;
use App\Models\QuarterlyRecap;
use App\Models\TrailTwinMatchMember;
use App\Models\TrailTwinProfileSnapshot;
use App\Models\User;
use App\Models\UserCheckin;
use App\Services\TrailTwinService;
use Carbon\CarbonImmutable;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TrailTwinTest extends TestCase
{
    use RefreshDatabase;

    private Destination $pulag;

    private Destination $apo;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
        $this->pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        $this->apo = Destination::where('slug', 'mount-apo')->firstOrFail();
    }

    private function makeUser(string $name, bool $optIn = true, bool $publicRecaps = false): User
    {
        $user = User::factory()->create();
        $user->profile()->create([
            'display_name' => $name,
            'trail_twin_opt_in' => $optIn,
            'public_recaps' => $publicRecaps,
        ]);

        return $user;
    }

    private function addCheckin(User $user, Destination $dest, string $loggedAt, string $status = 'verified'): void
    {
        UserCheckin::create([
            'id' => Str::uuid()->toString(),
            'user_id' => $user->id,
            'destination_id' => $dest->id,
            'method' => $status === 'manual' ? 'manual' : 'gps',
            'verification_status' => $status,
            'logged_at' => CarbonImmutable::parse($loggedAt, 'UTC'),
            'verified_at' => $status === 'verified' ? CarbonImmutable::parse($loggedAt, 'UTC') : null,
            'awarded_points' => $status === 'verified' ? 200 : 0,
            'idempotency_key' => Str::uuid()->toString(),
        ]);
    }

    public function test_deterministic_matching_symmetry_exclusions_and_odd_counts(): void
    {
        $a = $this->makeUser('Alpha');
        $b = $this->makeUser('Beta');
        $c = $this->makeUser('Gamma');
        $optedOut = $this->makeUser('OptOut', optIn: false);
        $manualOnly = $this->makeUser('ManualOnly');

        // A, B, C all have verified climbs in 2026-Q3 (odd count = 3, so one stays unmatched).
        $this->addCheckin($a, $this->pulag, '2026-07-10 08:00:00');
        $this->addCheckin($b, $this->pulag, '2026-07-12 08:00:00');
        $this->addCheckin($c, $this->apo, '2026-08-01 08:00:00');
        $this->addCheckin($optedOut, $this->pulag, '2026-07-15 08:00:00');
        $this->addCheckin($manualOnly, $this->pulag, '2026-07-16 08:00:00', status: 'manual');

        // Block A <-> B so they cannot be matched despite identical climbs.
        DB::table('user_blocks')->insert([
            'blocker_user_id' => $a->id,
            'blocked_user_id' => $b->id,
        ]);

        $service = app(TrailTwinService::class);
        $now = CarbonImmutable::parse('2026-10-02 00:00:00', 'UTC');
        $period = $service->generateQuarter('2026-Q3', $now);

        // Re-running produces the exact same pairs without duplicating memberships.
        $service->generateQuarter('2026-Q3', $now);

        // Opted-out and manual-only users are excluded from matching.
        $this->assertFalse(TrailTwinMatchMember::where('period_id', $period->id)->where('user_id', $optedOut->id)->exists());
        $this->assertFalse(TrailTwinMatchMember::where('period_id', $period->id)->where('user_id', $manualOnly->id)->exists());

        // Exactly 1 match (2 members) out of 3 eligible users (odd count leaves 1 unmatched).
        $this->assertSame(2, TrailTwinMatchMember::where('period_id', $period->id)->count());

        // A and B are not matched with each other because of the block.
        $matchA = TrailTwinMatchMember::where('period_id', $period->id)->where('user_id', $a->id)->first();
        $matchB = TrailTwinMatchMember::where('period_id', $period->id)->where('user_id', $b->id)->first();
        $this->assertFalse($matchA !== null && $matchB !== null && $matchA->match_id === $matchB->match_id);

        // Unmatched eligible user still receives their own recap.
        $unmatchedUser = $matchA === null ? $a : $b;
        Sanctum::actingAs($unmatchedUser);
        $this->getJson('/api/v1/me/trail-twin/2026-Q3')
            ->assertOk()
            ->assertJsonPath('data.status', 'unmatched');
        $this->getJson('/api/v1/me/recaps/2026-Q3')
            ->assertOk()
            ->assertJsonPath('data.status', 'ready')
            ->assertJsonPath('data.recap.payload.verified_count', 1);

        // Opted-out user sees opted_out status.
        Sanctum::actingAs($optedOut);
        $this->getJson('/api/v1/me/trail-twin/2026-Q3')
            ->assertOk()
            ->assertJsonPath('data.status', 'opted_out');
    }

    public function test_snapshot_reconciliation_and_privacy_safe_share_card(): void
    {
        Storage::fake('local');
        Queue::fake();

        $hiker = $this->makeUser('Hiker', optIn: true, publicRecaps: false);
        $twin = $this->makeUser('Twin', optIn: true, publicRecaps: true);

        $this->addCheckin($hiker, $this->pulag, '2026-07-05 06:00:00');
        $this->addCheckin($hiker, $this->apo, '2026-07-20 06:00:00');
        $this->addCheckin($hiker, $this->pulag, '2026-08-01 06:00:00', status: 'manual');
        $this->addCheckin($hiker, $this->pulag, '2026-08-09 06:00:00', status: 'rejected');
        $this->addCheckin($twin, $this->pulag, '2026-07-10 06:00:00');

        $service = app(TrailTwinService::class);
        $period = $service->generateQuarter('2026-Q3', CarbonImmutable::parse('2026-10-05 00:00:00', 'UTC'));

        $snap = TrailTwinProfileSnapshot::where('period_id', $period->id)->where('user_id', $hiker->id)->firstOrFail();
        $this->assertSame(3, $snap->visit_count);
        $this->assertSame(2, $snap->verified_count);
        $this->assertSame(3, $snap->activity_days);

        // Cannot share while public_recaps = false.
        Sanctum::actingAs($hiker);
        $this->postJson('/api/v1/me/recaps/2026-Q3/share')
            ->assertStatus(403)
            ->assertJsonPath('code', 'recap_private');

        // Enable public_recaps via PATCH /me/privacy.
        $this->patchJson('/api/v1/me/privacy', ['public_recaps' => true])
            ->assertOk()
            ->assertJsonPath('data.public_recaps', true);

        $shared = $this->postJson('/api/v1/me/recaps/2026-Q3/share')->assertCreated();
        $token = $shared->json('data.token');
        $recap = QuarterlyRecap::where('period_id', $period->id)->where('user_id', $hiker->id)->firstOrFail();

        Queue::assertPushed(RenderRecapShareCardJob::class, fn ($job) => $job->recapId === $recap->id);
        (new RenderRecapShareCardJob($recap->id))->handle();

        // Public share omits email and GPS coordinates.
        $public = $this->getJson("/api/v1/recaps/share/{$token}")
            ->assertOk()
            ->assertJsonPath('data.share_card_status', 'ready');
        $this->assertStringNotContainsString($hiker->email, $public->getContent());
        $this->assertStringNotContainsString('latitude', $public->getContent());
        $this->assertStringContainsString('<svg', (string) $public->json('data.share_card_svg'));

        $this->assertStringNotContainsString('Twin', $public->getContent());
        $page = $this->get($shared->json('data.share_url'))->assertOk()->assertSee('<svg', false);
        $page->assertDontSee('Twin');

        // Expired share returns 410.
        $recap->update(['share_expires_at' => CarbonImmutable::now('UTC')->subMinute()]);
        $this->getJson("/api/v1/recaps/share/{$token}")
            ->assertStatus(410)
            ->assertJsonPath('code', 'share_expired');
        $this->get("/recaps/{$token}")->assertStatus(410)->assertSee('no longer available');
    }

    public function test_command_generates_closed_quarter_and_twin_can_withdraw(): void
    {
        $this->travelTo(CarbonImmutable::parse('2026-10-04 01:00:00', 'UTC'));
        $hiker = $this->makeUser('Hiker');
        $twin = $this->makeUser('Alex');
        $this->addCheckin($hiker, $this->pulag, '2026-07-05 06:00:00');
        $this->addCheckin($twin, $this->pulag, '2026-07-10 06:00:00');

        $this->artisan('trail-twin:generate 2026-Q4')->assertFailed();
        $this->artisan('trail-twin:generate')->assertSuccessful();

        Sanctum::actingAs($hiker);
        $this->getJson('/api/v1/me/trail-twin/latest')->assertJsonPath('data.match.twin.display_name', 'Alex');

        $twin->profile->update(['trail_twin_opt_in' => false]);
        $response = $this->getJson('/api/v1/me/trail-twin/latest')->assertJsonPath('data.status', 'unmatched');
        $this->assertStringNotContainsString('Alex', $response->getContent());
        $this->assertStringNotContainsString('Alex', $this->getJson('/api/v1/me/recaps/latest')->getContent());

        $twin->profile->update(['trail_twin_opt_in' => true]);
        DB::table('user_blocks')->insert(['blocker_user_id' => $twin->id, 'blocked_user_id' => $hiker->id]);
        $this->getJson('/api/v1/me/trail-twin/latest')->assertJsonPath('data.status', 'unmatched');
    }
}
