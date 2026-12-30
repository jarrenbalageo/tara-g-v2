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
            $period = htmlspecialchars((string) ($payload['period'] ?? 'Quarter'), ENT_XML1);
            $verified = (int) ($payload['verified_count'] ?? 0);
            $visits = (int) ($payload['visit_count'] ?? 0);
            $elevation = number_format((int) ($payload['total_elevation_m'] ?? 0));
            $twinName = isset($payload['twin']['display_name'])
                ? htmlspecialchars((string) $payload['twin']['display_name'], ENT_XML1)
                : 'Solo quarter';

            // Privacy-safe editorial SVG card: no GPS coordinates, email, or private trip details.
            $svg = <<<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="1350" viewBox="0 0 1080 1350">
  <rect width="1080" height="1350" fill="#F4F0ED"/>
  <rect x="64" y="64" width="952" height="1222" rx="32" fill="#FBFAF8" stroke="#CFCBC8" stroke-width="2"/>
  <circle cx="128" cy="144" r="10" fill="#F683F6"/>
  <text x="156" y="152" font-family="monospace" font-size="24" fill="#5C5B59">TRAIL TWIN · {$period}</text>
  <text x="120" y="290" font-family="sans-serif" font-size="72" font-weight="600" fill="#12110E">Quarterly climb</text>
  <text x="120" y="470" font-family="monospace" font-size="26" fill="#5C5B59">VERIFIED SUMMITS</text>
  <text x="120" y="545" font-family="sans-serif" font-size="80" font-weight="600" fill="#12110E">{$verified}</text>
  <text x="120" y="670" font-family="monospace" font-size="26" fill="#5C5B59">TOTAL VISITS</text>
  <text x="120" y="745" font-family="sans-serif" font-size="64" fill="#12110E">{$visits}</text>
  <text x="120" y="870" font-family="monospace" font-size="26" fill="#5C5B59">ELEVATION GAINED</text>
  <text x="120" y="945" font-family="sans-serif" font-size="64" fill="#12110E">{$elevation} m</text>
  <text x="120" y="1090" font-family="monospace" font-size="26" fill="#5C5B59">TRAIL TWIN</text>
  <text x="120" y="1160" font-family="sans-serif" font-size="48" fill="#12110E">{$twinName}</text>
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
