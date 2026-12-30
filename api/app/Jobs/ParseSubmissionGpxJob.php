<?php

namespace App\Jobs;

use App\Models\DestinationSubmission;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class ParseSubmissionGpxJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public function __construct(public readonly string $submissionId) {}

    public function handle(): void
    {
        $submission = DestinationSubmission::whereKey($this->submissionId)->first();
        if ($submission === null || $submission->gpx_path === null) {
            return;
        }

        if (! Storage::disk('local')->exists($submission->gpx_path)) {
            $this->markFailed($submission, 'GPX file could not be read.');

            return;
        }

        $xml = Storage::disk('local')->get($submission->gpx_path);
        $points = $this->extractPoints($xml);
        if (count($points) < 2) {
            $this->markFailed($submission, 'GPX file must contain at least 2 valid track or route points.');

            return;
        }

        $coords = implode(', ', array_map(fn (array $p) => "{$p[0]} {$p[1]}", $points));
        $wkt = "LINESTRING({$coords})";

        $row = DB::selectOne(
            'SELECT ROUND(ST_Length(ST_GeogFromText(?)))::integer AS distance_m',
            [$wkt],
        );
        $distance = (int) ($row->distance_m ?? 0);
        if ($distance <= 0) {
            $this->markFailed($submission, 'GPX track has zero length.');

            return;
        }

        DB::update(
            'UPDATE destination_submissions
             SET gpx_parsed_path = ST_GeogFromText(?),
                 gpx_distance_m = ?,
                 gpx_status = ?,
                 gpx_error = NULL,
                 updated_at = now()
             WHERE id = ?',
            [$wkt, $distance, 'parsed', $submission->id],
        );
    }

    /** @return list<array{0: float, 1: float}> [lng, lat] */
    private function extractPoints(string $xml): array
    {
        $previous = libxml_use_internal_errors(true);
        $doc = simplexml_load_string($xml, 'SimpleXMLElement', LIBXML_NONET);
        libxml_clear_errors();
        libxml_use_internal_errors($previous);

        if ($doc === false) {
            return [];
        }

        $doc->registerXPathNamespace('gpx', 'http://www.topografix.com/GPX/1/1');
        $nodes = $doc->xpath('//gpx:trkpt | //gpx:rtept | //trkpt | //rtept');
        if (! is_array($nodes)) {
            return [];
        }

        $points = [];
        foreach ($nodes as $node) {
            $attrs = $node->attributes();
            if ($attrs === null || ! isset($attrs['lat'], $attrs['lon'])) {
                continue;
            }
            $lat = (float) $attrs['lat'];
            $lng = (float) $attrs['lon'];
            if (! is_finite($lat) || ! is_finite($lng) || $lat < -90 || $lat > 90 || $lng < -180 || $lng > 180) {
                continue;
            }
            $points[] = [$lng, $lat];
        }

        return $points;
    }

    private function markFailed(DestinationSubmission $submission, string $error): void
    {
        $submission->update([
            'gpx_status' => 'failed',
            'gpx_error' => $error,
        ]);
    }
}
