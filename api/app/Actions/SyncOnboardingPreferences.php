<?php

namespace App\Actions;

use App\Models\User;
use Illuminate\Support\Facades\DB;

class SyncOnboardingPreferences
{
    public function handle(User $user, array $payload): void
    {
        $categories = array_values(array_unique($payload['categories'] ?? []));
        $difficulties = array_values(array_unique($payload['difficulties'] ?? []));
        $homeRegion = $payload['home_region'] ?? null;

        DB::table('user_category_preferences')->where('user_id', $user->id)->delete();
        DB::table('user_difficulty_preferences')->where('user_id', $user->id)->delete();

        foreach ($categories as $category) {
            DB::table('user_category_preferences')->insert([
                'user_id' => $user->id,
                'category' => $category,
                'created_at' => now(),
            ]);
        }
        foreach ($difficulties as $difficulty) {
            DB::table('user_difficulty_preferences')->insert([
                'user_id' => $user->id,
                'difficulty' => $difficulty,
                'created_at' => now(),
            ]);
        }

        $user->profile()->update(['home_region' => $homeRegion]);
        $user->onboardingState()->updateOrCreate(
            ['user_id' => $user->id],
            ['current_step' => 4, 'completed_at' => now()],
        );
    }
}
