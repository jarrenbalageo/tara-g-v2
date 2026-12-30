<?php

use App\Exceptions\TrailTwinDomainException;
use App\Services\TrailTwinService;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('trail-twin:generate {period=latest}', function (TrailTwinService $service) {
    try {
        $service->generateQuarter($this->argument('period'));
    } catch (TrailTwinDomainException $error) {
        $this->error($error->getMessage());

        return 1;
    }
    $this->info('Recaps generated.');

    return 0;
})->purpose('Generate recaps and Trail Twin matches for a closed quarter');

// Waits out the 72-hour review window. Reruns are no-ops, so a missed day catches up.
Schedule::command('trail-twin:generate')
    ->dailyAt('01:00')
    ->when(fn () => now('UTC')->gte(now('UTC')->startOfQuarter()->addDays(3)))
    ->withoutOverlapping();
