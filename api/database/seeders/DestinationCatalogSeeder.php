<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class DestinationCatalogSeeder extends Seeder
{
    public function run(): void
    {
        foreach ($this->fixtures() as $fixture) {
            $this->upsertFixture($fixture);
        }
    }

    /**
     * @return list<array<string, mixed>>
     */
    private function fixtures(): array
    {
        $now = now();

        return [
            [
                'slug' => 'mount-pulag',
                'name' => 'Mount Pulag',
                'category' => 'peak',
                'difficulty' => 'major',
                'region' => 'CAR',
                'lat' => 16.596,
                'lng' => 120.899,
                'elevation_m' => 2922,
                'access_status' => 'open',
                'checked_at' => $now,
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
            [
                'slug' => 'mount-apo',
                'name' => 'Mount Apo',
                'category' => 'peak',
                'difficulty' => 'technical',
                'region' => 'Region XI',
                'lat' => 6.987,
                'lng' => 125.271,
                'elevation_m' => 2954,
                'access_status' => 'open',
                'checked_at' => $now,
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
            [
                'slug' => 'mount-batulao',
                'name' => 'Mount Batulao',
                'category' => 'peak',
                'difficulty' => 'minor',
                'region' => 'Region IV-A',
                'lat' => 14.045,
                'lng' => 120.811,
                'elevation_m' => 811,
                'access_status' => 'closed',
                'checked_at' => $now,
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
            [
                'slug' => 'mount-pinatubo',
                'name' => 'Mount Pinatubo',
                'category' => 'peak',
                'difficulty' => 'major',
                'region' => 'Region III',
                'lat' => 15.142,
                'lng' => 120.350,
                'elevation_m' => 1486,
                'access_status' => 'open',
                'checked_at' => $now->copy()->subDays(91),
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
            [
                'slug' => 'mount-daraitan',
                'name' => 'Mount Daraitan',
                'category' => 'peak',
                'difficulty' => 'minor',
                'region' => 'Region IV-A',
                'lat' => 14.598,
                'lng' => 121.403,
                'elevation_m' => 739,
                'access_status' => 'open',
                'checked_at' => $now,
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
            [
                'slug' => 'mines-view-park',
                'name' => 'Mines View Park',
                'category' => 'viewpoint',
                'difficulty' => 'minor',
                'region' => 'CAR',
                'lat' => 16.423,
                'lng' => 120.627,
                'elevation_m' => 1500,
                'access_status' => 'open',
                'checked_at' => $now,
                'registration_required' => null,
                'guide_required' => null,
                'fees_text' => null,
            ],
        ];
    }

    /**
     * @param  array<string, mixed>  $fixture
     */
    private function upsertFixture(array $fixture): void
    {
        $now = now();
        $checkedAt = $fixture['checked_at'];
        $location = DB::raw(sprintf(
            "ST_GeogFromText('SRID=4326;POINT(%s %s)')",
            $fixture['lng'],
            $fixture['lat'],
        ));

        $destinationValues = [
            'name' => $fixture['name'],
            'category' => $fixture['category'],
            'difficulty' => $fixture['difficulty'],
            'region' => $fixture['region'],
            'location' => $location,
            'elevation_m' => $fixture['elevation_m'],
            'source' => 'curated',
            'status' => 'verified',
            'verified_at' => $now,
            'updated_at' => $now,
        ];

        if (! DB::table('destinations')->where('slug', $fixture['slug'])->exists()) {
            $destinationValues['created_at'] = $now;
        }

        DB::table('destinations')->updateOrInsert(
            ['slug' => $fixture['slug']],
            $destinationValues,
        );

        $destinationId = DB::table('destinations')->where('slug', $fixture['slug'])->value('id');

        $trailValues = [
            'name' => $fixture['name'],
            'source' => 'curated',
            'is_main' => true,
            'difficulty' => $fixture['difficulty'],
            'access_status' => $fixture['access_status'],
            'access_status_checked_at' => $checkedAt,
            'registration_required' => $fixture['registration_required'],
            'guide_required' => $fixture['guide_required'],
            'fees_text' => $fixture['fees_text'],
            'updated_at' => $now,
        ];

        $trailId = DB::table('destination_trails')
            ->where('destination_id', $destinationId)
            ->where('is_main', true)
            ->value('id');

        if ($trailId) {
            DB::table('destination_trails')->where('id', $trailId)->update($trailValues);
        } else {
            $trailId = (string) Str::uuid();
            DB::table('destination_trails')->insert(array_merge($trailValues, [
                'id' => $trailId,
                'destination_id' => $destinationId,
                'created_at' => $now,
            ]));
        }

        $eventValues = [
            'access_status' => $fixture['access_status'],
            'checked_at' => $checkedAt,
            'effective_from' => $checkedAt->toDateString(),
        ];

        $eventId = DB::table('destination_trail_status_events')
            ->where('trail_id', $trailId)
            ->value('id');

        if ($eventId) {
            DB::table('destination_trail_status_events')->where('id', $eventId)->update($eventValues);
        } else {
            DB::table('destination_trail_status_events')->insert(array_merge($eventValues, [
                'id' => (string) Str::uuid(),
                'trail_id' => $trailId,
                'created_at' => $now,
            ]));
        }
    }
}
