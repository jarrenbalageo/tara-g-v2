<?php

namespace App\Jobs;

use App\Models\QuarterlyRecap;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Storage;

class RenderRecapShareCardJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public function __construct(public readonly string $recapId) {}

    public function handle(): void
    {
        $recap = QuarterlyRecap::find($this->recapId);
        if ($recap === null) {
            return;
        }

        try {
            $payload = $recap->payload ?? [];
            [$year, $quarter] = explode('-Q', (string) $payload['period']);
            $months = ['Jan – Mar', 'Apr – Jun', 'Jul – Sep', 'Oct – Dec'][(int) $quarter - 1];
            $year = (int) $year;
            $verified = (int) ($payload['verified_count'] ?? 0);
            $days = (int) ($payload['activity_days'] ?? 0);
            $elevation = number_format((int) ($payload['total_elevation_m'] ?? 0));

            // Totals only: no names, places, dates or GPS data.
            $svg = <<<SVG
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1350" role="img" aria-label="{$months} {$year}: {$verified} verified summits, {$elevation} m summit elevation, {$days} active days">
  <rect width="1080" height="1350" fill="#F4F0ED"/>
  <g fill="none" stroke="#E6E2DF" stroke-width="3">
    <path d="M0 760 Q270 560 540 690 T1080 600"/>
    <path d="M0 830 Q270 630 540 760 T1080 670"/>
    <path d="M0 900 Q270 700 540 830 T1080 740"/>
  </g>
  <g font-family="Inter, Helvetica, Arial, sans-serif" fill="#12110E">
    <text x="80" y="190" font-size="112" font-weight="500">{$months}</text>
    <text x="80" y="310" font-size="112" fill="#5C5B59">{$year}</text>
    <text x="80" y="760" font-size="300" font-weight="500">{$verified}</text>
    <text x="80" y="1130" font-size="68" font-weight="500">{$elevation} m</text>
    <text x="680" y="1130" font-size="68" font-weight="500">{$days}</text>
  </g>
  <g font-family="IBM Plex Mono, Menlo, monospace" font-size="28" letter-spacing="2" fill="#5C5B59">
    <circle cx="90" cy="831" r="10" fill="#F683F6"/>
    <text x="116" y="841">VERIFIED SUMMITS</text>
    <text x="80" y="1185">SUMMIT ELEVATION</text>
    <text x="680" y="1185">ACTIVE DAYS</text>
  </g>
</svg>
SVG;

            $path = "recap-cards/{$recap->id}.svg";
            Storage::disk('local')->put($path, $svg);

            $recap->update([
                'share_card_path' => $path,
                'share_card_status' => 'ready',
            ]);
        } catch (\Throwable $error) {
            report($error);
            $recap->update(['share_card_status' => 'failed']);
        }
    }
}
