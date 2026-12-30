<?php

namespace App\Services;

use App\Exceptions\TripRoomDomainException;
use App\Models\TripRoom;
use App\Models\TripRoomAddon;
use App\Models\TripRoomAttendance;
use App\Models\TripRoomMember;
use App\Models\TripRoomMemberAddon;
use App\Models\TripRoomReport;
use App\Models\User;
use App\Models\UserBlock;
use App\Models\UserCheckin;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class TripRoomService
{
    public function inviteUrl(string $token): string
    {
        $base = rtrim((string) config('services.trip_rooms.web_base_url', 'https://tarag.pages.dev'), '/');

        return $base.'/j/'.$token;
    }

    public function normalizeToken(string $raw): string
    {
        $raw = trim($raw);
        if (str_contains($raw, '/j/')) {
            $parts = explode('/j/', $raw);
            $raw = (string) end($parts);
        }

        return trim((string) (strtok($raw, '?#') ?: $raw), '/');
    }

    public function joinedCount(TripRoom $room): int
    {
        return $room->members()->where('status', 'joined')->count();
    }

    public function memberRow(TripRoom $room, string $userId): ?TripRoomMember
    {
        return $room->members()->where('user_id', $userId)->first();
    }

    public function isJoinedMember(TripRoom $room, string $userId): bool
    {
        return $room->members()->where('user_id', $userId)->where('status', 'joined')->exists();
    }

    /**
     * @param  array{title: string, destination_id: string, target_at: string, max_slots: int, invite_expires_at?: ?string}  $data
     * @return array{room: TripRoom, token: string}
     */
    public function create(User $host, array $data): array
    {
        [$token, $hex] = $this->newToken();
        $expiresAt = isset($data['invite_expires_at']) && $data['invite_expires_at'] !== null
            ? CarbonImmutable::parse($data['invite_expires_at'])->setTimezone('UTC')
            : CarbonImmutable::now('UTC')->addDays(7);

        $room = DB::transaction(function () use ($host, $data, $hex, $expiresAt) {
            $room = TripRoom::create([
                'host_user_id' => $host->id,
                'destination_id' => $data['destination_id'],
                'title' => $data['title'],
                'target_at' => CarbonImmutable::parse($data['target_at'])->setTimezone('UTC'),
                'max_slots' => (int) $data['max_slots'],
                'status' => 'open',
                'invite_token_digest' => DB::raw("decode('{$hex}', 'hex')"),
                'invite_expires_at' => $expiresAt,
            ]);

            TripRoomMember::create([
                'room_id' => $room->id,
                'user_id' => $host->id,
                'role' => 'host',
                'status' => 'joined',
                'joined_at' => CarbonImmutable::now('UTC'),
            ]);

            TripRoomAttendance::create([
                'room_id' => $room->id,
                'user_id' => $host->id,
                'status' => 'pending',
            ]);

            return $room;
        });

        return ['room' => $room, 'token' => $token];
    }

    public function update(User $host, TripRoom $room, array $data): TripRoom
    {
        return DB::transaction(function () use ($host, $room, $data) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertHost($host, $locked);
            $this->assertStatus($locked, ['open']);

            if (isset($data['max_slots']) && (int) $data['max_slots'] < $this->joinedCount($locked)) {
                $this->fail('validation', 'max_slots cannot be below the current member count.', 422);
            }

            if (isset($data['title'])) {
                $locked->title = $data['title'];
            }
            if (isset($data['target_at'])) {
                $locked->target_at = CarbonImmutable::parse($data['target_at'])->setTimezone('UTC');
            }
            if (isset($data['max_slots'])) {
                $locked->max_slots = (int) $data['max_slots'];
            }
            if (array_key_exists('invite_expires_at', $data) && $data['invite_expires_at'] !== null) {
                $locked->invite_expires_at = CarbonImmutable::parse($data['invite_expires_at'])->setTimezone('UTC');
            }
            $locked->save();

            return $locked;
        });
    }

    public function lock(User $host, TripRoom $room): TripRoom
    {
        return DB::transaction(function () use ($host, $room) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertHost($host, $locked);
            $this->assertStatus($locked, ['open']);
            $locked->status = 'locked';
            $locked->save();

            return $locked;
        });
    }

    public function complete(User $host, TripRoom $room): TripRoom
    {
        return DB::transaction(function () use ($host, $room) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertHost($host, $locked);
            $this->assertStatus($locked, ['open', 'locked']);
            $locked->status = 'completed';
            $locked->completed_at = CarbonImmutable::now('UTC');
            $locked->save();

            return $locked;
        });
    }

    public function cancel(User $host, TripRoom $room): TripRoom
    {
        return DB::transaction(function () use ($host, $room) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertHost($host, $locked);
            $this->assertStatus($locked, ['open', 'locked']);
            $locked->status = 'cancelled';
            $locked->cancelled_at = CarbonImmutable::now('UTC');
            $locked->save();

            return $locked;
        });
    }

    public function rotateInvite(User $host, TripRoom $room, ?string $expiresAt): string
    {
        return DB::transaction(function () use ($host, $room, $expiresAt) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertHost($host, $locked);
            $this->assertStatus($locked, ['open', 'locked']);

            [$token, $hex] = $this->newToken();
            $locked->invite_token_digest = DB::raw("decode('{$hex}', 'hex')");
            $locked->invite_expires_at = $expiresAt !== null
                ? CarbonImmutable::parse($expiresAt)->setTimezone('UTC')
                : CarbonImmutable::now('UTC')->addDays(7);
            $locked->save();

            return $token;
        });
    }

    public function joinByToken(User $user, string $rawToken): TripRoom
    {
        $token = $this->normalizeToken($rawToken);
        if ($token === '') {
            $this->fail('invalid_invite', 'Invite link is not valid.', 404);
        }
        $hex = hash('sha256', $token);
        $found = TripRoom::whereRaw("invite_token_digest = decode(?, 'hex')", [$hex])->first();
        if ($found === null) {
            $this->fail('invalid_invite', 'Invite link is not valid.', 404);
        }

        return DB::transaction(function () use ($user, $found, $hex, $token) {
            $room = TripRoom::whereKey($found->id)->lockForUpdate()->firstOrFail();
            if (! hash_equals($this->digestBytes($room->invite_token_digest), hash('sha256', $token, true))) {
                $this->fail('invalid_invite', 'Invite link is not valid.', 404);
            }
            if (CarbonImmutable::parse($room->invite_expires_at)->lte(CarbonImmutable::now('UTC'))) {
                $this->fail('invite_expired', 'This invite has expired.', 410);
            }
            $this->assertJoinable($room);
            if ($this->blockedBetween($room->host_user_id, $user->id)) {
                $this->fail('forbidden', 'You cannot join this room.', 403);
            }

            $member = $this->memberRow($room, $user->id);
            if ($member !== null && $member->status === 'joined') {
                return $room;
            }
            if ($this->joinedCount($room) >= (int) $room->max_slots) {
                $this->fail('room_full', 'This room is full.', 409);
            }

            if ($member === null) {
                TripRoomMember::create([
                    'room_id' => $room->id,
                    'user_id' => $user->id,
                    'role' => 'member',
                    'status' => 'joined',
                    'joined_at' => CarbonImmutable::now('UTC'),
                ]);
            } else {
                TripRoomMember::where('room_id', $room->id)->where('user_id', $user->id)->update([
                    'status' => 'joined',
                    'role' => 'member',
                    'joined_at' => CarbonImmutable::now('UTC'),
                    'left_at' => null,
                ]);
            }

            if (TripRoomAttendance::where('room_id', $room->id)->where('user_id', $user->id)->first() === null) {
                TripRoomAttendance::create([
                    'room_id' => $room->id,
                    'user_id' => $user->id,
                    'status' => 'pending',
                ]);
            }

            return $room;
        });
    }

    public function leave(User $user, TripRoom $room): void
    {
        DB::transaction(function () use ($user, $room) {
            $locked = TripRoom::whereKey($room->id)->lockForUpdate()->firstOrFail();
            $this->assertMember($user, $locked);
            if ($locked->host_user_id === $user->id) {
                $this->fail('host_cannot_leave', 'Hosts cannot leave their own room. Complete or cancel it instead.', 409);
            }
            $this->assertStatus($locked, ['open', 'locked']);

            TripRoomMember::where('room_id', $locked->id)->where('user_id', $user->id)->update([
                'status' => 'left',
                'left_at' => CarbonImmutable::now('UTC'),
            ]);
            TripRoomAttendance::where('room_id', $locked->id)->where('user_id', $user->id)->delete();
        });
    }

    public function addAddon(User $host, TripRoom $room, array $data): TripRoomAddon
    {
        $this->assertHost($host, $room);
        $this->assertStatus($room, ['open', 'locked']);
        if ($room->addons()->where('name', $data['name'])->exists()) {
            $this->fail('validation', 'An add-on with this name already exists.', 422);
        }

        return TripRoomAddon::create([
            'room_id' => $room->id,
            'name' => $data['name'],
            'capacity' => $data['capacity'] ?? null,
            'is_active' => true,
        ]);
    }

    public function updateAddon(User $host, TripRoom $room, TripRoomAddon $addon, array $data): TripRoomAddon
    {
        $this->assertHost($host, $room);
        $this->assertAddonInRoom($room, $addon);

        if (array_key_exists('name', $data) && $data['name'] !== $addon->name
            && $room->addons()->where('name', $data['name'])->exists()) {
            $this->fail('validation', 'An add-on with this name already exists.', 422);
        }
        if (array_key_exists('capacity', $data) && $data['capacity'] !== null
            && (int) $data['capacity'] < $addon->selections()->count()) {
            $this->fail('validation', 'Capacity cannot be below the current selection count.', 422);
        }

        $addon->fill($data);
        $addon->save();

        return $addon;
    }

    public function selectAddon(User $user, TripRoom $room, TripRoomAddon $addon): void
    {
        $this->assertMember($user, $room);
        $this->assertAddonInRoom($room, $addon);

        DB::transaction(function () use ($user, $room, $addon) {
            $locked = TripRoomAddon::whereKey($addon->id)->lockForUpdate()->firstOrFail();
            $this->assertStatus($room->fresh(), ['open', 'locked']);
            if (! $locked->is_active) {
                $this->fail('validation', 'This add-on is not available.', 422);
            }
            $existing = TripRoomMemberAddon::where('addon_id', $locked->id)
                ->where('user_id', $user->id)
                ->first();
            if ($existing !== null) {
                return;
            }
            if ($locked->capacity !== null && $locked->selections()->count() >= (int) $locked->capacity) {
                $this->fail('addon_full', 'This add-on is full.', 409);
            }
            TripRoomMemberAddon::create([
                'addon_id' => $locked->id,
                'room_id' => $room->id,
                'user_id' => $user->id,
                'selected_at' => CarbonImmutable::now('UTC'),
            ]);
        });
    }

    public function deselectAddon(User $user, TripRoom $room, TripRoomAddon $addon): void
    {
        $this->assertMember($user, $room);
        $this->assertAddonInRoom($room, $addon);
        TripRoomMemberAddon::where('addon_id', $addon->id)->where('user_id', $user->id)->delete();
    }

    public function markAttendance(User $host, TripRoom $room, string $userId, string $status): TripRoomAttendance
    {
        $this->assertHost($host, $room);
        $this->assertStatus($room, ['open', 'locked']);
        if (! $this->isJoinedMember($room, $userId)) {
            $this->fail('validation', 'That user is not a member of this room.', 422);
        }

        $values = [
            'status' => $status,
            'confirmed_at' => CarbonImmutable::now('UTC'),
            'checkin_id' => null,
        ];
        if (TripRoomAttendance::where('room_id', $room->id)->where('user_id', $userId)->exists()) {
            TripRoomAttendance::where('room_id', $room->id)->where('user_id', $userId)->update($values);
        } else {
            TripRoomAttendance::create(['room_id' => $room->id, 'user_id' => $userId, ...$values]);
        }

        return TripRoomAttendance::where('room_id', $room->id)->where('user_id', $userId)->first();
    }

    public function confirmAttendance(User $user, TripRoom $room, ?string $checkinId): TripRoomAttendance
    {
        $this->assertMember($user, $room);
        $this->assertStatus($room, ['open', 'locked']);

        if ($checkinId !== null && $checkinId !== '') {
            $checkin = UserCheckin::whereKey($checkinId)
                ->where('user_id', $user->id)
                ->where('destination_id', $room->destination_id)
                ->first();
            if ($checkin === null) {
                $this->fail('validation', 'That check-in does not belong to this room.', 422);
            }
            $linked = TripRoomAttendance::where('checkin_id', $checkinId)
                ->where('user_id', '<>', $user->id)
                ->exists();
            if ($linked) {
                $this->fail('validation', 'That check-in is already linked to attendance.', 422);
            }
        }

        $values = [
            'status' => 'attended',
            'confirmed_at' => CarbonImmutable::now('UTC'),
            'checkin_id' => $checkinId !== '' ? $checkinId : null,
        ];
        if (TripRoomAttendance::where('room_id', $room->id)->where('user_id', $user->id)->exists()) {
            TripRoomAttendance::where('room_id', $room->id)->where('user_id', $user->id)->update($values);
        } else {
            TripRoomAttendance::create(['room_id' => $room->id, 'user_id' => $user->id, ...$values]);
        }

        return TripRoomAttendance::where('room_id', $room->id)->where('user_id', $user->id)->first();
    }

    public function report(User $reporter, TripRoom $room, string $reportedId, string $reason): TripRoomReport
    {
        $this->assertMember($reporter, $room);
        if ($reportedId === $reporter->id) {
            $this->fail('validation', 'You cannot report yourself.', 422);
        }
        if (! $this->isJoinedMember($room, $reportedId)) {
            $this->fail('validation', 'You can only report a room member.', 422);
        }

        return TripRoomReport::create([
            'room_id' => $room->id,
            'reporter_user_id' => $reporter->id,
            'reported_user_id' => $reportedId,
            'reason' => $reason,
            'status' => 'pending',
        ]);
    }

    public function block(User $user, string $blockedId): void
    {
        if ($blockedId === $user->id) {
            $this->fail('validation', 'You cannot block yourself.', 422);
        }
        UserBlock::firstOrCreate(
            ['blocker_user_id' => $user->id, 'blocked_user_id' => $blockedId],
            ['created_at' => CarbonImmutable::now('UTC')],
        );
    }

    public function unblock(User $user, string $blockedId): void
    {
        UserBlock::where('blocker_user_id', $user->id)->where('blocked_user_id', $blockedId)->delete();
    }

    /** @return Collection<int, TripRoom> */
    public function myRooms(User $user, ?string $status): Collection
    {
        return TripRoom::query()
            ->where(function ($q) use ($user) {
                $q->where('host_user_id', $user->id)
                    ->orWhereHas('members', fn ($m) => $m->where('user_id', $user->id)->where('status', 'joined'));
            })
            ->when($status !== null, fn ($q) => $q->where('status', $status))
            ->orderBy('target_at')
            ->get();
    }

    /**
     * Public-safe room payload. Raw invite tokens are never included;
     * create/rotate responses add them separately.
     */
    public function present(TripRoom $room, ?User $viewer): array
    {
        $room->loadMissing(['destination', 'host.profile', 'members.user.profile', 'addons', 'attendance']);
        $joined = $room->members->where('status', 'joined')->values();
        $joinedCount = $joined->count();
        $myMember = $viewer !== null ? $this->memberRow($room, $viewer->id) : null;
        $attendanceByUser = $room->attendance->keyBy('user_id');
        $addonSelections = $room->addons->mapWithKeys(fn (TripRoomAddon $a) => [
            $a->id => [
                'count' => $a->selections()->count(),
                'byMe' => $viewer !== null && $a->selections()->where('user_id', $viewer->id)->exists(),
            ],
        ]);

        return [
            'id' => $room->id,
            'title' => $room->title,
            'status' => $room->status,
            'target_at' => $room->target_at?->toIso8601String(),
            'max_slots' => (int) $room->max_slots,
            'joined_count' => $joinedCount,
            'is_full' => $joinedCount >= (int) $room->max_slots,
            'invite_expires_at' => $room->invite_expires_at?->toIso8601String(),
            'completed_at' => $room->completed_at?->toIso8601String(),
            'cancelled_at' => $room->cancelled_at?->toIso8601String(),
            'created_at' => $room->created_at?->toIso8601String(),
            'destination' => $room->destination === null ? null : [
                'id' => $room->destination->id,
                'name' => $room->destination->name,
                'slug' => $room->destination->slug,
                'category' => $room->destination->category,
                'difficulty' => $room->destination->difficulty,
                'region' => $room->destination->region,
            ],
            'host' => $this->userSummary($room->host),
            'is_host' => $viewer !== null && $room->host_user_id === $viewer->id,
            'my_user_id' => $viewer?->id,
            'my_membership_status' => $myMember?->status,
            'my_attendance_status' => $viewer !== null ? ($attendanceByUser[$viewer->id]?->status ?? null) : null,
            'members' => $joined->map(fn (TripRoomMember $m) => array_merge(
                $this->userSummary($m->user),
                [
                    'role' => $m->role,
                    'joined_at' => $m->joined_at?->toIso8601String(),
                    'attendance_status' => $attendanceByUser[$m->user_id]?->status ?? 'pending',
                ],
            ))->all(),
            'addons' => $room->addons->map(fn (TripRoomAddon $a) => [
                'id' => $a->id,
                'name' => $a->name,
                'capacity' => $a->capacity,
                'is_active' => (bool) $a->is_active,
                'selected_count' => $addonSelections[$a->id]['count'],
                'selected_by_me' => $addonSelections[$a->id]['byMe'],
            ])->all(),
            'attendance' => $room->attendance
                ->filter(fn (TripRoomAttendance $a) => $joined->contains('user_id', $a->user_id))
                ->map(fn (TripRoomAttendance $a) => [
                    'user_id' => $a->user_id,
                    'status' => $a->status,
                    'confirmed_at' => $a->confirmed_at?->toIso8601String(),
                    'checkin_id' => $viewer !== null && $a->user_id === $viewer->id ? $a->checkin_id : null,
                ])
                ->values()
                ->all(),
        ];
    }

    private function newToken(): array
    {
        $token = Str::random(48);

        return [$token, hash('sha256', $token)];
    }

    private function digestBytes(mixed $value): string
    {
        if (is_resource($value)) {
            rewind($value);

            return (string) stream_get_contents($value);
        }

        return (string) $value;
    }

    private function fail(string $code, string $message, int $status = 409): never
    {
        throw new TripRoomDomainException($code, $message, $status);
    }

    private function assertHost(User $user, TripRoom $room): void
    {
        if ($room->host_user_id !== $user->id) {
            $this->fail('forbidden', 'Only the host can do that.', 403);
        }
    }

    private function assertMember(User $user, TripRoom $room): void
    {
        if (! $this->isJoinedMember($room, $user->id)) {
            $this->fail('forbidden', 'Only room members can do that.', 403);
        }
    }

    private function assertStatus(TripRoom $room, array $allowed): void
    {
        if (in_array($room->status, $allowed, true)) {
            return;
        }
        match ($room->status) {
            'completed' => $this->fail('already_completed', 'This room is already completed.'),
            'cancelled' => $this->fail('room_cancelled', 'This room was cancelled.'),
            'locked' => $this->fail('room_locked', 'This room is locked.'),
            default => $this->fail('invalid_transition', 'This room can no longer do that.'),
        };
    }

    private function assertJoinable(TripRoom $room): void
    {
        match ($room->status) {
            'open' => null,
            'locked' => $this->fail('room_locked', 'This room is locked and no longer accepts joins.', 409),
            'completed' => $this->fail('already_completed', 'This room is already completed.'),
            'cancelled' => $this->fail('room_cancelled', 'This room was cancelled.'),
            default => $this->fail('invalid_transition', 'This room can no longer be joined.'),
        };
    }

    private function assertAddonInRoom(TripRoom $room, TripRoomAddon $addon): void
    {
        if ($addon->room_id !== $room->id) {
            $this->fail('validation', 'Add-on not found in this room.', 422);
        }
    }

    private function blockedBetween(string $a, string $b): bool
    {
        return UserBlock::where(function ($q) use ($a, $b) {
            $q->where(fn ($q) => $q->where('blocker_user_id', $a)->where('blocked_user_id', $b))
                ->orWhere(fn ($q) => $q->where('blocker_user_id', $b)->where('blocked_user_id', $a));
        })->exists();
    }

    private function userSummary(?User $user): ?array
    {
        if ($user === null) {
            return null;
        }

        return [
            'user_id' => $user->id,
            'display_name' => $user->profile?->display_name ?: 'Hiker',
            'avatar_url' => $user->profile?->avatar_url,
        ];
    }
}
