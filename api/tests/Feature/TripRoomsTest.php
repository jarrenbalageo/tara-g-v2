<?php

namespace Tests\Feature;

use App\Models\Destination;
use App\Models\TripRoom;
use App\Models\User;
use App\Models\UserCheckin;
use Carbon\CarbonImmutable;
use Database\Seeders\DestinationCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TripRoomsTest extends TestCase
{
    use RefreshDatabase;

    private Destination $destination;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DestinationCatalogSeeder::class);
        $this->destination = Destination::where('slug', 'mount-pulag')->firstOrFail();
    }

    private function makeUser(string $name, bool $admin = false): User
    {
        $user = User::factory()->create(['is_admin' => $admin]);
        $user->profile()->create(['display_name' => $name]);

        return $user;
    }

    private function createRoom(User $host, int $maxSlots = 2, array $extra = []): array
    {
        Sanctum::actingAs($host);
        $response = $this->postJson('/api/v1/trip-rooms', array_merge([
            'destination_id' => $this->destination->id,
            'title' => 'Pulag sunrise climb',
            'target_at' => CarbonImmutable::now('UTC')->addDays(30)->toIso8601String(),
            'max_slots' => $maxSlots,
        ], $extra))->assertCreated();

        return [
            'id' => $response->json('data.id'),
            'token' => $response->json('data.invite_token'),
            'response' => $response,
        ];
    }

    private function join(User $user, string $token)
    {
        Sanctum::actingAs($user);

        return $this->postJson('/api/v1/trip-rooms/join', ['token' => $token]);
    }

    public function test_create_occupies_host_slot_and_stores_only_token_digest(): void
    {
        $host = $this->makeUser('Host Hanna');
        $created = $this->createRoom($host);

        $created['response']
            ->assertJsonPath('data.joined_count', 1)
            ->assertJsonPath('data.is_host', true)
            ->assertJsonPath('data.status', 'open')
            ->assertJsonPath('data.host.display_name', 'Host Hanna');

        $this->assertNotEmpty($created['token']);
        $this->assertStringStartsWith('https://tarag.pages.dev/j/'.$created['token'], $created['response']->json('data.invite_url'));

        $room = TripRoom::find($created['id']);
        $stored = $room->invite_token_digest;
        if (is_resource($stored)) {
            rewind($stored);
            $stored = (string) stream_get_contents($stored);
        }
        $this->assertSame(hash('sha256', $created['token'], true), $stored);
        $this->assertStringNotContainsString($created['token'], $stored);

        $content = $created['response']->getContent();
        $this->assertStringNotContainsString('invite_token_digest', $content);
        $this->assertStringNotContainsString($host->email, $content);
    }

    public function test_final_slot_fill_duplicate_join_and_leave_frees_slot(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $late = $this->makeUser('Late');
        $room = $this->createRoom($host, 2);

        $this->join($guest, $room['token'])->assertOk()->assertJsonPath('data.joined_count', 2);
        // Duplicate join is idempotent, even when the room is now full.
        $this->join($guest, $room['token'])->assertOk()->assertJsonPath('data.joined_count', 2);

        $this->join($late, $room['token'])->assertStatus(409)->assertJsonPath('code', 'room_full');

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/leave")->assertOk()
            ->assertJsonPath('data.my_membership_status', 'left');

        $this->join($late, $room['token'])->assertOk()->assertJsonPath('data.joined_count', 2);
    }

    public function test_expired_and_rotated_invites_are_rejected(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $room = $this->createRoom($host, 5);

        Sanctum::actingAs($host);
        $rotated = $this->postJson("/api/v1/trip-rooms/{$room['id']}/invite/rotate")->assertOk();
        $newToken = $rotated->json('data.invite_token');
        $this->assertNotEmpty($newToken);
        $this->assertNotSame($room['token'], $newToken);

        $this->join($guest, $room['token'])->assertStatus(404)->assertJsonPath('code', 'invalid_invite');
        $this->join($guest, $newToken)->assertOk();

        $room2 = $this->createRoom($host, 5);
        $this->travel(8)->days();
        $this->join($guest, $room2['token'])->assertStatus(410)->assertJsonPath('code', 'invite_expired');
    }

    public function test_only_members_can_view_and_host_only_transitions_apply(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $outsider = $this->makeUser('Outsider');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        Sanctum::actingAs($outsider);
        $this->getJson("/api/v1/trip-rooms/{$room['id']}")->assertStatus(403)->assertJsonPath('code', 'forbidden');
        $this->getJson("/api/v1/trip-rooms/{$room['id']}/members")->assertStatus(403);

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/lock")->assertStatus(403);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/invite/rotate")->assertStatus(403);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/addons", ['name' => 'Porter'])->assertStatus(403);

        Sanctum::actingAs($host);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/leave")->assertStatus(409)->assertJsonPath('code', 'host_cannot_leave');
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/lock")->assertOk()->assertJsonPath('data.status', 'locked');

        $this->join($outsider, $room['token'])->assertStatus(409)->assertJsonPath('code', 'room_locked');

        Sanctum::actingAs($host);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/lock")->assertStatus(409)->assertJsonPath('code', 'room_locked');
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/complete")->assertOk()->assertJsonPath('data.status', 'completed');
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/lock")->assertStatus(409)->assertJsonPath('code', 'already_completed');
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/cancel")->assertStatus(409)->assertJsonPath('code', 'already_completed');
    }

    public function test_addon_capacity_is_enforced(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $other = $this->makeUser('Other');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();
        $this->join($other, $room['token'])->assertOk();

        Sanctum::actingAs($host);
        $addon = $this->postJson("/api/v1/trip-rooms/{$room['id']}/addons", [
            'name' => 'Porter',
            'capacity' => 1,
        ])->assertCreated();
        $addonId = $addon->json('data.id');

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/addons/{$addonId}/select")->assertOk()
            ->assertJsonPath('data.addons.0.selected_by_me', true);
        // Re-selecting is idempotent.
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/addons/{$addonId}/select")->assertOk();

        Sanctum::actingAs($other);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/addons/{$addonId}/select")
            ->assertStatus(409)->assertJsonPath('code', 'addon_full');
    }

    public function test_attendance_never_creates_checkins_and_validates_link(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        Sanctum::actingAs($host);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance", [
            'user_id' => $guest->id,
            'status' => 'attended',
        ])->assertOk()->assertJsonPath('data.status', 'attended');
        $this->assertSame(0, UserCheckin::count());

        $own = UserCheckin::create([
            'user_id' => $guest->id,
            'destination_id' => $this->destination->id,
            'method' => 'gps',
            'verification_status' => 'verified',
            'logged_at' => CarbonImmutable::now('UTC'),
            'idempotency_key' => \Illuminate\Support\Str::uuid()->toString(),
        ]);
        $foreign = UserCheckin::create([
            'user_id' => $host->id,
            'destination_id' => $this->destination->id,
            'method' => 'gps',
            'verification_status' => 'verified',
            'logged_at' => CarbonImmutable::now('UTC'),
            'idempotency_key' => \Illuminate\Support\Str::uuid()->toString(),
        ]);

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance/confirm", [
            'checkin_id' => $foreign->id,
        ])->assertStatus(422);

        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance/confirm", [
            'checkin_id' => $own->id,
        ])->assertOk()
            ->assertJsonPath('data.status', 'attended')
            ->assertJsonPath('data.checkin_id', $own->id);
        $this->assertSame(2, UserCheckin::count());
    }

    public function test_report_enters_admin_queue_and_block_prevents_join(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $admin = $this->makeUser('Admin', true);
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/reports", [
            'reported_user_id' => $guest->id,
            'reason' => 'Reporting myself should fail',
        ])->assertStatus(422);

        $report = $this->postJson("/api/v1/trip-rooms/{$room['id']}/reports", [
            'reported_user_id' => $host->id,
            'reason' => 'Host was abusive',
        ])->assertCreated();
        $reportId = $report->json('data.id');

        $this->getJson('/api/v1/admin/trip-room-reports')->assertStatus(403);

        Sanctum::actingAs($admin);
        $this->getJson('/api/v1/admin/trip-room-reports')->assertOk()
            ->assertJsonPath('data.0.id', $reportId)
            ->assertJsonPath('data.0.status', 'pending');
        $this->patchJson("/api/v1/admin/trip-room-reports/{$reportId}", ['status' => 'reviewed'])
            ->assertOk()->assertJsonPath('data.status', 'reviewed');

        // Blocking the host prevents joining their next room.
        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/users/{$host->id}/blocks")->assertCreated();
        $room2 = $this->createRoom($host, 5);
        $this->join($guest, $room2['token'])->assertStatus(403)->assertJsonPath('code', 'forbidden');
    }

    public function test_member_payloads_hide_private_fields(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        Sanctum::actingAs($guest);
        $show = $this->getJson("/api/v1/trip-rooms/{$room['id']}")->assertOk();
        $members = $this->getJson("/api/v1/trip-rooms/{$room['id']}/members")->assertOk();

        foreach ([$show, $members] as $response) {
            $content = $response->getContent();
            $this->assertStringNotContainsString($host->email, $content);
            $this->assertStringNotContainsString('invite_token_digest', $content);
            $this->assertStringNotContainsString('"phone"', $content);
            $this->assertStringNotContainsString('latitude', $content);
        }
        $this->assertStringNotContainsString('invite_token', $show->getContent());

        $this->getJson('/api/v1/trip-rooms')->assertOk()
            ->assertJsonPath('data.0.id', $room['id'])
            ->assertJsonPath('data.0.my_attendance_status', 'pending');
    }

    public function test_other_members_checkin_ids_are_hidden(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        $checkin = UserCheckin::create([
            'user_id' => $guest->id,
            'destination_id' => $this->destination->id,
            'method' => 'gps',
            'verification_status' => 'verified',
            'logged_at' => CarbonImmutable::now('UTC'),
            'idempotency_key' => \Illuminate\Support\Str::uuid()->toString(),
        ]);

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance/confirm", [
            'checkin_id' => $checkin->id,
        ])->assertOk();

        $guestView = collect($this->getJson("/api/v1/trip-rooms/{$room['id']}")->assertOk()->json('data.attendance'))
            ->keyBy('user_id');
        $this->assertSame($checkin->id, $guestView[$guest->id]['checkin_id']);

        Sanctum::actingAs($host);
        $hostView = collect($this->getJson("/api/v1/trip-rooms/{$room['id']}")->assertOk()->json('data.attendance'))
            ->keyBy('user_id');
        $this->assertNull($hostView[$guest->id]['checkin_id']);
    }

    public function test_terminal_room_rejects_leave_and_attendance_changes(): void
    {
        $host = $this->makeUser('Host');
        $guest = $this->makeUser('Guest');
        $room = $this->createRoom($host, 5);
        $this->join($guest, $room['token'])->assertOk();

        Sanctum::actingAs($host);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/complete")->assertOk();
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance", [
            'user_id' => $guest->id,
            'status' => 'attended',
        ])->assertStatus(409)->assertJsonPath('code', 'already_completed');

        Sanctum::actingAs($guest);
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/attendance/confirm")
            ->assertStatus(409)->assertJsonPath('code', 'already_completed');
        $this->postJson("/api/v1/trip-rooms/{$room['id']}/leave")
            ->assertStatus(409)->assertJsonPath('code', 'already_completed');
    }

    public function test_status_filter_applies_to_hosted_rooms_and_invite_uses_config(): void
    {
        config(['services.trip_rooms.web_base_url' => 'https://example.tarag.test']);

        $host = $this->makeUser('Host');
        $open = $this->createRoom($host, 5);
        $done = $this->createRoom($host, 5);

        $this->assertStringStartsWith('https://example.tarag.test/j/', $open['response']->json('data.invite_url'));

        Sanctum::actingAs($host);
        $this->postJson("/api/v1/trip-rooms/{$done['id']}/complete")->assertOk();

        $this->getJson('/api/v1/trip-rooms?status=completed')->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $done['id']);
    }
}
