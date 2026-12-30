<?php

namespace Tests\Feature;

use App\Jobs\ParseSubmissionGpxJob;
use App\Models\Destination;
use App\Models\DestinationSubmission;
use App\Models\User;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CommunitySitesTest extends TestCase
{
    use RefreshDatabase;

    private Destination $pulag;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
        $this->pulag = Destination::where('slug', 'mount-pulag')->firstOrFail();
    }

    private function makeUser(string $name, bool $admin = false): User
    {
        $user = User::factory()->create(['is_admin' => $admin]);
        $user->profile()->create(['display_name' => $name]);

        return $user;
    }

    /** @return array{lat: float, lng: float} */
    private function pointAtDistance(Destination $dest, float $meters): array
    {
        $row = DB::selectOne(
            'SELECT ST_Y(ST_Project(location, ?::float8, 0::float8)::geometry) AS lat,
                    ST_X(ST_Project(location, ?::float8, 0::float8)::geometry) AS lng
             FROM destinations WHERE id = ?',
            [$meters, $meters, $dest->id],
        );

        return ['lat' => (float) $row->lat, 'lng' => (float) $row->lng];
    }

    public function test_duplicate_boundary_at_299_300_and_301_meters(): void
    {
        $hiker = $this->makeUser('Hiker');
        Sanctum::actingAs($hiker);

        $p299 = $this->pointAtDistance($this->pulag, 299);
        $p300 = $this->pointAtDistance($this->pulag, 300);
        $p301 = $this->pointAtDistance($this->pulag, 301);

        $this->getJson("/api/v1/submissions/nearby?latitude={$p299['lat']}&longitude={$p299['lng']}&category=peak")
            ->assertOk()
            ->assertJsonPath('data.destinations.0.id', $this->pulag->id);

        $this->getJson("/api/v1/submissions/nearby?latitude={$p300['lat']}&longitude={$p300['lng']}&category=peak")
            ->assertOk()
            ->assertJsonPath('data.destinations.0.id', $this->pulag->id);

        $this->getJson("/api/v1/submissions/nearby?latitude={$p301['lat']}&longitude={$p301['lng']}&category=peak")
            ->assertOk()
            ->assertJsonCount(0, 'data.destinations');

        // Different category within 299 m is not flagged as a duplicate.
        $this->getJson("/api/v1/submissions/nearby?latitude={$p299['lat']}&longitude={$p299['lng']}&category=waterfall")
            ->assertOk()
            ->assertJsonCount(0, 'data.destinations');
    }

    public function test_unapproved_submissions_stay_out_of_public_catalog_and_approve_is_idempotent(): void
    {
        $hiker = $this->makeUser('Hiker');
        $admin = $this->makeUser('Admin', true);
        Sanctum::actingAs($hiker);

        $created = $this->postJson('/api/v1/submissions', [
            'name' => 'Secret Ridge Peak',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => 16.7000,
            'longitude' => 120.9000,
            'elevation_m' => 2400,
            'difficulty' => 'technical',
            'registration_required' => true,
            'registration_note' => 'Barangay hall logbook',
            'guide_required' => true,
            'fees_text' => 'PHP 250 environmental fee',
            'access_status' => 'open',
        ])->assertCreated();

        $submissionId = $created->json('data.id');
        $created->assertJsonPath('data.status', 'pending');

        // Public catalog must not expose the unapproved submission or its metadata.
        $catalog = $this->getJson('/api/v1/destinations')->assertOk()->getContent();
        $this->assertStringNotContainsString('Secret Ridge Peak', $catalog);
        $this->assertStringNotContainsString('Barangay hall logbook', $catalog);

        // Admin moves to in_review then approves.
        Sanctum::actingAs($admin);
        $this->postJson("/api/v1/admin/submissions/{$submissionId}/review", [
            'reason' => 'Checking coordinates',
        ])->assertOk()->assertJsonPath('data.status', 'in_review');

        $approved = $this->postJson("/api/v1/admin/submissions/{$submissionId}/approve", [
            'reason' => 'Verified summit coordinates',
        ])->assertOk();

        $promotedId = $approved->json('data.promoted_destination_id');
        $this->assertNotNull($promotedId);

        // Second approval cannot create a duplicate destination.
        $this->postJson("/api/v1/admin/submissions/{$submissionId}/approve", [
            'reason' => 'Duplicate click',
        ])->assertStatus(409)->assertJsonPath('code', 'already_approved');

        $this->assertSame(1, Destination::where('name', 'Secret Ridge Peak')->count());

        // Moderation history is append-only and records both transitions.
        $this->getJson("/api/v1/admin/submissions/{$submissionId}/events")
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.to_status', 'in_review')
            ->assertJsonPath('data.1.to_status', 'approved');
    }

    public function test_submitter_and_moderator_authorization(): void
    {
        $owner = $this->makeUser('Owner');
        $other = $this->makeUser('Other');
        $admin = $this->makeUser('Admin', true);

        Sanctum::actingAs($owner);
        $id = $this->postJson('/api/v1/submissions', [
            'name' => 'Hidden Falls',
            'category' => 'waterfall',
            'region' => 'Region IV-A',
            'latitude' => 14.3000,
            'longitude' => 121.5000,
        ])->assertCreated()->json('data.id');

        Sanctum::actingAs($other);
        $this->getJson("/api/v1/submissions/{$id}")->assertStatus(403);
        $this->postJson("/api/v1/submissions/{$id}/withdraw")->assertStatus(403);
        $this->getJson('/api/v1/admin/submissions')->assertStatus(403);
        $this->getJson("/api/v1/admin/submissions/{$id}/events")->assertStatus(403);
        $this->postJson("/api/v1/admin/submissions/{$id}/approve", ['reason' => 'nope'])->assertStatus(403);

        // Owner can withdraw while pending.
        Sanctum::actingAs($owner);
        $this->postJson("/api/v1/submissions/{$id}/withdraw")
            ->assertOk()
            ->assertJsonPath('data.status', 'withdrawn');

        // Withdrawn submission cannot be approved by admin.
        Sanctum::actingAs($admin);
        $this->postJson("/api/v1/admin/submissions/{$id}/approve", ['reason' => 'too late'])
            ->assertStatus(409)
            ->assertJsonPath('code', 'invalid_transition');
    }

    public function test_three_unique_verified_visits_mark_eligible_for_review(): void
    {
        $owner = $this->makeUser('Owner');
        $v1 = $this->makeUser('V1');
        $v2 = $this->makeUser('V2');
        $v3 = $this->makeUser('V3');

        Sanctum::actingAs($owner);
        $id = $this->postJson('/api/v1/submissions', [
            'name' => 'North Camp',
            'category' => 'camp',
            'region' => 'CAR',
            'latitude' => 16.6500,
            'longitude' => 120.8500,
        ])->assertCreated()->json('data.id');

        foreach ([$v1, $v2] as $visitor) {
            Sanctum::actingAs($visitor);
            $this->postJson("/api/v1/submissions/{$id}/verifications", [
                'latitude' => 16.6501,
                'longitude' => 120.8501,
                'accuracy_m' => 12.5,
            ])->assertCreated();
        }

        // Duplicate verification by v1 does not increase unique count.
        Sanctum::actingAs($v1);
        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6501,
            'longitude' => 120.8501,
            'accuracy_m' => 10,
        ])->assertCreated();

        Sanctum::actingAs($owner);
        $this->getJson("/api/v1/submissions/{$id}")
            ->assertOk()
            ->assertJsonPath('data.verified_visit_count', 2)
            ->assertJsonPath('data.eligible_for_review', false);

        Sanctum::actingAs($v3);
        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6502,
            'longitude' => 120.8502,
            'accuracy_m' => 8,
        ])->assertCreated();

        Sanctum::actingAs($owner);
        $this->getJson("/api/v1/submissions/{$id}")
            ->assertOk()
            ->assertJsonPath('data.verified_visit_count', 3)
            ->assertJsonPath('data.eligible_for_review', true);
    }

    public function test_gpx_upload_dispatches_and_parses_valid_and_malformed_files(): void
    {
        Storage::fake('local');
        Queue::fake();

        $hiker = $this->makeUser('Hiker');
        Sanctum::actingAs($hiker);

        $validGpx = <<<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<gpx version="1.1" xmlns="http://www.topografix.com/GPX/1/1">
  <trk><trkseg>
    <trkpt lat="16.6000" lon="120.8000"></trkpt>
    <trkpt lat="16.6100" lon="120.8000"></trkpt>
  </trkseg></trk>
</gpx>
XML;
        $file = UploadedFile::fake()->createWithContent('ridge.gpx', $validGpx);
        $created = $this->post('/api/v1/submissions', [
            'name' => 'GPX Ridge',
            'category' => 'trail',
            'region' => 'CAR',
            'latitude' => 16.6000,
            'longitude' => 120.8000,
            'gpx' => $file,
        ], ['Accept' => 'application/json'])->assertCreated();

        $id = $created->json('data.id');
        Queue::assertPushed(ParseSubmissionGpxJob::class, fn ($job) => $job->submissionId === $id);

        (new ParseSubmissionGpxJob($id))->handle();

        $parsed = DestinationSubmission::findOrFail($id);
        $this->assertSame('parsed', $parsed->gpx_status);
        $this->assertGreaterThan(1000, $parsed->gpx_distance_m);

        // Malformed GPX marks gpx_status = failed without throwing.
        $badFile = UploadedFile::fake()->createWithContent('bad.gpx', '<not-valid-xml');
        $badId = $this->post('/api/v1/submissions', [
            'name' => 'Bad GPX Trail',
            'category' => 'trail',
            'region' => 'CAR',
            'latitude' => 16.6200,
            'longitude' => 120.8200,
            'gpx' => $badFile,
        ], ['Accept' => 'application/json'])->assertCreated()->json('data.id');

        (new ParseSubmissionGpxJob($badId))->handle();

        $failed = DestinationSubmission::findOrFail($badId);
        $this->assertSame('failed', $failed->gpx_status);
        $this->assertNotNull($failed->gpx_error);
    }

    public function test_catalog_fields_are_stored_from_a_multipart_submission(): void
    {
        Queue::fake();
        Storage::fake('local');
        Sanctum::actingAs($this->makeUser('Hiker'));

        $this->post('/api/v1/submissions', [
            'name' => 'North Ridge',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => '16.9',
            'longitude' => '120.1',
            'registration_required' => '1',
            'registration_note' => 'Register at the hall',
            'guide_required' => '0',
            'fees_text' => 'PHP 200',
            'access_status' => 'open',
            'gpx' => UploadedFile::fake()->createWithContent('ridge.gpx', '<gpx/>'),
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('data.registration_required', true)
            ->assertJsonPath('data.registration_note', 'Register at the hall')
            ->assertJsonPath('data.guide_required', false)
            ->assertJsonPath('data.fees_text', 'PHP 200')
            ->assertJsonPath('data.access_status', 'open')
            ->assertJsonPath('data.gpx_status', 'pending');
    }

    public function test_verifications_require_proximity_accuracy_and_a_different_user(): void
    {
        $owner = $this->makeUser('Owner');
        $visitor = $this->makeUser('Visitor');

        Sanctum::actingAs($owner);
        $id = $this->postJson('/api/v1/submissions', [
            'name' => 'North Camp',
            'category' => 'camp',
            'region' => 'CAR',
            'latitude' => 16.6500,
            'longitude' => 120.8500,
        ])->assertCreated()->json('data.id');

        // The submitter cannot verify their own site.
        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6500, 'longitude' => 120.8500, 'accuracy_m' => 10,
        ])->assertStatus(403)->assertJsonPath('code', 'forbidden');

        Sanctum::actingAs($visitor);

        // Far away, poor accuracy and mock locations do not count.
        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.7500, 'longitude' => 120.8500, 'accuracy_m' => 10,
        ])->assertStatus(422)->assertJsonPath('code', 'outside_radius');

        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6500, 'longitude' => 120.8500, 'accuracy_m' => 80,
        ])->assertStatus(422)->assertJsonPath('code', 'poor_accuracy');

        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6500, 'longitude' => 120.8500, 'accuracy_m' => 10, 'is_mock' => true,
        ])->assertStatus(422)->assertJsonPath('code', 'mock_location');

        $this->assertSame(0, DestinationSubmission::findOrFail($id)->verifications()->count());

        $this->postJson("/api/v1/submissions/{$id}/verifications", [
            'latitude' => 16.6500, 'longitude' => 120.8500, 'accuracy_m' => 10,
        ])->assertCreated();
    }

    public function test_resubmitting_with_the_same_idempotency_key_returns_the_same_submission(): void
    {
        Sanctum::actingAs($this->makeUser('Hiker'));
        $payload = [
            'name' => 'Retry Ridge',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => 16.7000,
            'longitude' => 120.9000,
            'idempotency_key' => '123e4567-e89b-12d3-a456-426614174000',
        ];

        $first = $this->postJson('/api/v1/submissions', $payload)->assertCreated();
        $second = $this->postJson('/api/v1/submissions', $payload)->assertCreated();

        $this->assertSame($first->json('data.id'), $second->json('data.id'));
        $this->assertSame(1, DestinationSubmission::where('name', 'Retry Ridge')->count());

        $payload['idempotency_key'] = '123e4567-e89b-12d3-a456-426614174001';
        $third = $this->postJson('/api/v1/submissions', $payload)->assertCreated();
        $this->assertNotSame($first->json('data.id'), $third->json('data.id'));
    }

    public function test_nearby_hides_other_users_unapproved_submissions(): void
    {
        $owner = $this->makeUser('Owner');
        $other = $this->makeUser('Other');
        $admin = $this->makeUser('Admin', true);

        Sanctum::actingAs($owner);
        $id = $this->postJson('/api/v1/submissions', [
            'name' => 'Hidden Ridge',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => 16.7000,
            'longitude' => 120.9000,
        ])->assertCreated()->json('data.id');

        Sanctum::actingAs($other);
        $this->postJson('/api/v1/submissions', [
            'name' => 'Neighbor Ridge',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => 16.7005,
            'longitude' => 120.9000,
        ])->assertCreated();

        // Another signed-in user sees only their own submission, never the owner's.
        $response = $this->getJson('/api/v1/submissions/nearby?latitude=16.7000&longitude=120.9000&category=peak')
            ->assertOk()
            ->assertJsonCount(1, 'data.submissions')
            ->assertJsonPath('data.submissions.0.name', 'Neighbor Ridge');
        $this->assertStringNotContainsString('Hidden Ridge', $response->getContent());
        $this->assertStringNotContainsString($id, $response->getContent());

        // The submitter still sees their own nearby submission.
        Sanctum::actingAs($owner);
        $this->getJson('/api/v1/submissions/nearby?latitude=16.7000&longitude=120.9000&category=peak')
            ->assertOk()
            ->assertJsonPath('data.submissions.0.id', $id);

        // Moderators see other users' submissions when reviewing duplicates.
        Sanctum::actingAs($admin);
        $this->getJson("/api/v1/admin/submissions/{$id}/nearby")
            ->assertOk()
            ->assertJsonCount(1, 'data.submissions')
            ->assertJsonPath('data.submissions.0.name', 'Neighbor Ridge');
    }

    public function test_approve_without_difficulty_fails_until_the_moderator_sets_one(): void
    {
        $hiker = $this->makeUser('Hiker');
        $admin = $this->makeUser('Admin', true);

        Sanctum::actingAs($hiker);
        $id = $this->postJson('/api/v1/submissions', [
            'name' => 'Mystery Peak',
            'category' => 'peak',
            'region' => 'CAR',
            'latitude' => 16.7000,
            'longitude' => 120.9000,
        ])->assertCreated()->json('data.id');

        Sanctum::actingAs($admin);
        $this->postJson("/api/v1/admin/submissions/{$id}/approve", ['reason' => 'ok'])
            ->assertStatus(422)
            ->assertJsonPath('code', 'missing_difficulty');
        $this->assertSame(0, Destination::where('name', 'Mystery Peak')->count());

        $approved = $this->postJson("/api/v1/admin/submissions/{$id}/approve", [
            'reason' => 'ok', 'difficulty' => 'major',
        ])->assertOk();

        $destination = Destination::findOrFail($approved->json('data.promoted_destination_id'));
        $this->assertSame('major', $destination->difficulty);
        $this->assertSame(200, $destination->base_points);
    }
}
