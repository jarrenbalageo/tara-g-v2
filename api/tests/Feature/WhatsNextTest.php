<?php

namespace Tests\Feature;

use App\Models\Destination;
use App\Models\User;
use Carbon\CarbonImmutable;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class WhatsNextTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
    }

    public function test_pick_never_returns_closed_trail_and_respects_filters(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        for ($i = 0; $i < 12; $i++) {
            $response = $this->postJson('/api/v1/discovery/pick', [
                'difficulties' => ['major'],
            ])->assertOk();

            $data = $response->json('data');
            $this->assertNotNull($data, "Pick $i returned null");
            $this->assertSame('major', $data['difficulty']);
            $this->assertNotSame('closed', $data['trail']['access_status'] ?? null);
            $this->assertNotSame('Mount Batulao', $data['name']);
            $this->assertArrayHasKey('eligible_count', $response->json('meta'));
        }
    }

    public function test_pick_returns_unknown_for_stale_status(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        // Pinatubo stale >90d; force pick by excluding everything else eligible
        $all = Destination::query()->where('status', 'verified')->pluck('id')->all();
        $pinatubo = Destination::where('slug', 'mount-pinatubo')->firstOrFail();
        $exclude = array_values(array_diff($all, [$pinatubo->id]));

        $response = $this->postJson('/api/v1/discovery/pick', [
            'exclude_ids' => $exclude,
        ])->assertOk();

        $this->assertSame($pinatubo->id, $response->json('data.id'));
        $this->assertSame('unknown', $response->json('meta.access_status'));
    }

    public function test_pick_empty_returns_relax_suggestions(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/discovery/pick', [
            'difficulties' => ['technical'],
            'regions' => ['NCR'],
        ])->assertOk();

        $this->assertNull($response->json('data'));
        $relax = $response->json('meta.relax');
        $this->assertContains('difficulties', $relax);
        $this->assertContains('regions', $relax);
    }

    public function test_save_is_idempotent_and_unsave_removes(): void
    {
        $user = User::factory()->create();
        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        Sanctum::actingAs($user);

        $this->putJson("/api/v1/me/saved-destinations/{$pulag->id}")->assertCreated();
        $this->putJson("/api/v1/me/saved-destinations/{$pulag->id}")->assertCreated();

        $this->assertDatabaseCount('saved_destinations', 1);

        $list = $this->getJson('/api/v1/me/saved-destinations')->assertOk();
        $this->assertCount(1, $list->json('data'));
        $this->assertSame($pulag->id, $list->json('data.0.id'));

        $this->deleteJson("/api/v1/me/saved-destinations/{$pulag->id}")->assertOk();
        $this->assertDatabaseCount('saved_destinations', 0);
    }

    public function test_pick_excludes_recent_when_alternatives_exist(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
        $pulag->status = 'verified';
        $pulag->save();

        // Record 20 recent recommendations all pointing at Pulag — but pool has
        // other verified open destinations, so pick must avoid it when possible.
        // Seeder has 6 verified destinations; exclude 5 via exclude_ids leaving Pulag + 1 other.
        $others = Destination::query()
            ->where('status', 'verified')
            ->where('id', '!=', $pulag->id)
            ->pluck('id')
            ->all();
        $keepOther = $others[0];
        $excludeExcept = array_values(array_diff($others, [$keepOther]));

        for ($i = 0; $i < 20; $i++) {
            \App\Models\DestinationRecommendation::create([
                'user_id' => $user->id,
                'destination_id' => $pulag->id,
                'filter_fingerprint' => hash('sha256', 'test'),
                'recommended_at' => CarbonImmutable::now('UTC')->subMinutes(20 - $i),
            ]);
        }

        $response = $this->postJson('/api/v1/discovery/pick', [
            'exclude_ids' => $excludeExcept,
        ])->assertOk();

        $this->assertSame($keepOther, $response->json('data.id'));
        $this->assertGreaterThan(0, $response->json('meta.excluded_recent_count'));
    }
}
