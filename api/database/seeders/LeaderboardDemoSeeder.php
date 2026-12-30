<?php

namespace Database\Seeders;

use App\Models\Destination;
use App\Models\LeaderboardPeriod;
use App\Models\PointEvent;
use App\Models\User;
use App\Services\LeaderboardService;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class LeaderboardDemoSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(DestinationCatalogSeeder::class);

        $now = CarbonImmutable::now('UTC');
        $current = LeaderboardPeriod::monthFor($now);
        $previous = LeaderboardPeriod::monthFor($now->subMonth());

        $pulag = Destination::where('slug', 'mount-pulag')->first();
        $apo = Destination::where('slug', 'mount-apo')->first();
        $pinatubo = Destination::where('slug', 'mount-pinatubo')->first();
        $daraitan = Destination::where('slug', 'mount-daraitan')->first();

        if (! $pulag || ! $apo || ! $pinatubo || ! $daraitan) {
            return;
        }

        $hikers = [
            ['email' => 'maya@tarag.test', 'name' => 'Maya Santos', 'region' => 'CAR', 'climbs' => [[$apo, 300], [$pulag, 200], [$daraitan, 100]], 'prev' => [[$apo, 300]]],
            ['email' => 'kiko@tarag.test', 'name' => 'Kiko Reyes', 'region' => 'NCR', 'climbs' => [[$apo, 300], [$pulag, 200]], 'prev' => [[$pulag, 200]]],
            ['email' => 'tala@tarag.test', 'name' => 'Tala Mendoza', 'region' => 'Region XI', 'climbs' => [[$apo, 300], [$pinatubo, 100]], 'prev' => []],
            ['email' => 'paolo@tarag.test', 'name' => 'Paolo Cruz', 'region' => 'CAR', 'climbs' => [[$pulag, 200], [$daraitan, 100]], 'prev' => []],
            ['email' => 'ina@tarag.test', 'name' => 'Ina Bautista', 'region' => 'Region IV-A', 'climbs' => [[$pulag, 200]], 'prev' => []],
            ['email' => 'nico@tarag.test', 'name' => 'Nico Villanueva', 'region' => 'Region III', 'climbs' => [[$pinatubo, 100]], 'prev' => []],
        ];

        foreach ($hikers as $spec) {
            $user = User::firstOrCreate(
                ['email' => $spec['email']],
                [
                    'password_hash' => Hash::make('password123'),
                    'status' => 'active',
                    'email_verified_at' => $now,
                ],
            );
            $user->profile()->firstOrCreate(
                ['user_id' => $user->id],
                [
                    'display_name' => $spec['name'],
                    'home_region' => $spec['region'],
                ],
            );

            foreach ($spec['climbs'] as [$dest, $pts]) {
                PointEvent::firstOrCreate(
                    [
                        'user_id' => $user->id,
                        'destination_id' => $dest->id,
                        'period_id' => $current->id,
                        'event_type' => 'award',
                    ],
                    [
                        'award_month' => $current->starts_at->toDateString(),
                        'points' => $pts,
                    ],
                );
            }

            foreach ($spec['prev'] as [$dest, $pts]) {
                PointEvent::firstOrCreate(
                    [
                        'user_id' => $user->id,
                        'destination_id' => $dest->id,
                        'period_id' => $previous->id,
                        'event_type' => 'award',
                    ],
                    [
                        'award_month' => $previous->starts_at->toDateString(),
                        'points' => $pts,
                    ],
                );
            }
        }

        $service = app(LeaderboardService::class);
        $service->rebuildSnapshot($current, 'global', '*');
        foreach (['CAR', 'Region XI', 'Region III', 'Region IV-A'] as $region) {
            $service->rebuildSnapshot($current, 'region', $region);
        }
    }
}
