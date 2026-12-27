<?php

namespace Tests\Feature;

use App\Support\PublicAccessStatus;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class DestinationCatalogTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_status_is_unknown_when_stale_or_missing(): void
    {
        $this->assertSame('unknown', PublicAccessStatus::from('open', null));
        $this->assertSame('unknown', PublicAccessStatus::from('open', now()->subDays(91)));
        $this->assertSame('open', PublicAccessStatus::from('open', now()->subDays(2)));
        $this->assertSame('closed', PublicAccessStatus::from('closed', now()));
    }

    public function test_seeder_is_idempotent_on_slug(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $this->seed(DestinationCatalogSeeder::class);

        $this->assertSame(6, DB::table('destinations')->where('status', 'verified')->count());
        $this->assertSame(6, DB::table('destination_trails')->where('is_main', true)->count());
        $this->assertTrue(DB::table('destinations')->where('slug', 'mount-pulag')->exists());
        $this->assertTrue(DB::table('destinations')->where('slug', 'mines-view-park')->exists());
    }

    public function test_public_list_returns_only_verified_destinations(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        DB::table('destinations')->where('slug', 'mount-pulag')->update(['status' => 'seeded']);

        $this->getJson('/api/v1/destinations')
            ->assertOk()
            ->assertJsonMissing(['slug' => 'mount-pulag'])
            ->assertJsonPath('data.0.name', 'Mines View Park');
    }

    public function test_category_and_difficulty_filters_compose(): void
    {
        $this->seed(DestinationCatalogSeeder::class);

        $this->getJson('/api/v1/destinations?category=viewpoint&difficulty=minor')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.slug', 'mines-view-park');
    }

    public function test_invalid_filters_return_422(): void
    {
        $this->getJson('/api/v1/destinations?category=volcano')
            ->assertStatus(422)
            ->assertJsonPath('code', 'validation');
    }

    public function test_stale_checked_at_returns_unknown_status(): void
    {
        $this->seed(DestinationCatalogSeeder::class);

        $row = collect($this->getJson('/api/v1/destinations')->json('data'))
            ->firstWhere('slug', 'mount-pinatubo');
        $this->assertSame('unknown', $row['access_status']);
    }

    public function test_detail_returns_trail_fields_and_null_unknowns(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $id = DB::table('destinations')->where('slug', 'mount-daraitan')->value('id');

        $this->getJson('/api/v1/destinations/'.$id)
            ->assertOk()
            ->assertJsonPath('data.slug', 'mount-daraitan')
            ->assertJsonPath('data.trail.registration_required', null)
            ->assertJsonPath('data.trail.guide_required', null)
            ->assertJsonPath('data.trail.fees_text', null)
            ->assertJsonMissingPath('data.source_ref')
            ->assertJsonMissingPath('data.curated_fields');
    }

    public function test_unverified_or_unknown_detail_is_not_found(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        $id = DB::table('destinations')->where('slug', 'mount-pulag')->value('id');
        DB::table('destinations')->where('id', $id)->update(['status' => 'archived']);

        $this->getJson('/api/v1/destinations/'.$id)
            ->assertNotFound()
            ->assertJsonPath('code', 'not_found');
        $this->getJson('/api/v1/destinations/00000000-0000-0000-0000-000000000000')
            ->assertNotFound()
            ->assertJsonPath('code', 'not_found');
        $this->getJson('/api/v1/destinations/not-a-uuid')
            ->assertNotFound()
            ->assertJsonPath('code', 'not_found');
    }

    public function test_list_omits_internal_fields_and_paginates(): void
    {
        $this->seed(DestinationCatalogSeeder::class);
        for ($i = 0; $i < 16; $i++) {
            // Peak 7~~~ makes standard base64 emit '+', which a raw query string turns into a space.
            $name = $i === 7 ? 'Peak 7~~~' : 'Peak '.$i;
            $this->insertVerifiedPeak('peak-'.$i, $name);
        }

        $first = $this->getJson('/api/v1/destinations')->assertOk();
        $first->assertJsonCount(20, 'data');
        $cursor = $first->json('meta.next_cursor');
        $this->assertNotNull($cursor);
        $this->assertStringNotContainsString('+', $cursor);
        $this->assertStringNotContainsString('/', $cursor);
        $this->assertArrayNotHasKey('source_ref', $first->json('data.0'));
        $this->assertArrayNotHasKey('curated_fields', $first->json('data.0'));

        $second = $this->getJson('/api/v1/destinations?'.http_build_query([
            'cursor' => $cursor,
        ]))->assertOk();
        $this->assertNotEmpty($second->json('data'));
        $this->assertNull($second->json('meta.next_cursor'));
    }

    private function insertVerifiedPeak(string $slug, string $name): void
    {
        $now = now();
        $location = DB::raw("ST_GeogFromText('SRID=4326;POINT(120.5 16.5)')");

        DB::table('destinations')->insert([
            'name' => $name,
            'slug' => $slug,
            'category' => 'peak',
            'difficulty' => 'minor',
            'region' => 'CAR',
            'location' => $location,
            'elevation_m' => 1000,
            'source' => 'curated',
            'status' => 'verified',
            'verified_at' => $now,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        $destinationId = DB::table('destinations')->where('slug', $slug)->value('id');

        DB::table('destination_trails')->insert([
            'destination_id' => $destinationId,
            'name' => $name,
            'source' => 'curated',
            'is_main' => true,
            'difficulty' => 'minor',
            'access_status' => 'open',
            'access_status_checked_at' => $now,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
    }
}
