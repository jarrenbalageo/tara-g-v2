# Trip Rooms Design

Date: 2026-12-30. Brief: `docs/features/05-trip-rooms.md`. Schema: `database/schema/05-trip-rooms.sql`.

## Outcome

A host schedules a climb at a destination, shares an expiring invite, and
tracks who is coming. Membership is capacity-safe, attendance is recorded
without ever creating check-ins, and members can report or block each other.

## Scope

In: Laravel rooms/members/add-ons/attendance/reports/blocks API + Flutter
list, detail, join, create flows + offline stale room cache.

Out (deferred): Cloudflare Pages invite/preview site and App Links (project
name not yet picked), realtime broadcast, queued notifications, meetup point
(never collected), team score (none in spec).

## Domain rules

- Status flow: `open → locked → completed`, or `open|locked → cancelled`.
  Terminal states never transition again.
- Host is a member with role `host` and occupies one slot. Host cannot leave
  (`host_cannot_leave`); they complete or cancel instead.
- Join by invite token in one transaction: lock the `trip_rooms` row, then
  check token digest, expiry, status `open`, no block either way, and
  `joined count < max_slots`. Duplicate join is idempotent (returns room).
  A member who left may re-join while open and not full.
- Store only the SHA-256 digest of the invite token (unique). Raw token is
  returned once at create and rotate; rotation replaces the digest
  immediately, invalidating the old link. Default expiry +7 days.
- Add-ons are room-scoped; selections are one row per member/add-on.
  Selecting when selections reach addon `capacity` fails `addon_full`.
- Attendance: host marks members `attended|absent`; a member self-confirms
  `attended` (optionally linking their own check-in id; ownership and
  destination validated). Attendance never creates a check-in.
- Reports: member reports a host/member (`reporter <> reported`), lands in
  the admin queue (`pending → reviewed|dismissed`).
- Blocks reuse `user_blocks` (foundation migration). A block either way
  between joiner and host prevents joining.
- All mutations online-only. Last fetched room/list readable offline as stale.

## API (all `auth:sanctum` + `EnsureAccountIsActive`)

| Method | Path | Who |
|---|---|---|
| POST | `/trip-rooms` | any user (host) |
| GET | `/trip-rooms` | mine (hosting + joined) |
| GET | `/trip-rooms/{room}` | joined members only |
| PATCH | `/trip-rooms/{room}` | host, while `open` |
| POST | `/trip-rooms/{room}/lock\|complete\|cancel` | host |
| POST | `/trip-rooms/join` `{token}` | any user |
| POST | `/trip-rooms/{room}/leave` | member (not host) |
| POST | `/trip-rooms/{room}/invite/rotate` | host |
| GET | `/trip-rooms/{room}/members` | joined members only |
| POST/PATCH | `/trip-rooms/{room}/addons[/{addon}]` | host |
| POST/DELETE | `/trip-rooms/{room}/addons/{addon}/select` | member (own) |
| POST | `/trip-rooms/{room}/attendance` | host marks a member |
| POST | `/trip-rooms/{room}/attendance/confirm` | member self-confirm |
| POST | `/trip-rooms/{room}/reports` | member |
| POST/DELETE | `/users/{user}/blocks[/{blocked}]` | self |
| GET/PATCH | `/admin/trip-room-reports[/{report}]` | admin |

Validation: `title` ≤120, `target_at` after now, `max_slots` 2–100,
`destination_id` exists, `invite_expires_at` nullable after now (default
+7d). `max_slots` may not drop below current joined count.

Errors are typed JSON `{code, message}`: `invalid_invite`/`invite_expired`
(404/410), `room_full`, `room_locked`, `room_cancelled`, `already_completed`,
`invalid_transition`, `host_cannot_leave`, `addon_full` (409), `forbidden`
(403), validation (422).

`invite_url` is built from `TRIP_ROOM_WEB_BASE_URL` (placeholder host until
the Pages project is named). Flutter accepts a bare token or a pasted link.

## Privacy

Host/member payloads: display name + avatar URL only. Never email, phone,
exact meetup point, or coordinates. Non-members get 403 on room/member reads.

## Flutter

Feature `lib/features/trip_rooms/` mirroring `whats_next` structure.

- Tabs: 5th bottom-nav item `Trips`.
- List: my rooms as room cards (placeholder image, destination, date in
  mono, `joined/max` slots, host name, status chip). AppBar actions: join
  with invite, create.
- Detail: members (overflow: report, block), add-ons as selectable chips
  showing selected/capacity, attendance controls, host actions
  (lock, complete, cancel, rotate invite and copy link), leave.
- Create: destination preselected from destination detail or What's Next
  card (`/trip-rooms/new` with the destination id as route arguments),
  title, date/time, slots, invite expiry (24h/7d).
- Join: paste token or link → detail.
- Offline: room detail and my-list cached in `CacheEntries`
  (`trip_room:{id}`, `trip_rooms:mine`), shown stale with `Last updated`.
  Cleared on sign-out via the existing `onSignedOut` hook.
- Gamified layer is presentation only: no points, no celebration.

## Tests

Laravel `TripRoomsTest`: create occupies host slot; final-slot join then
next join `room_full`; duplicate join idempotent; expired and rotated tokens
rejected; non-member 403 on detail/members; host-only transitions and
invalid-transition 409s; host leave 409; addon capacity; host-mark and
self-confirm attendance (+ foreign check-in link rejected, no check-in
created); self-report 422, admin queue review; block prevents join; raw
token absent from DB and responses after create/rotate; no email/phone keys.

Flutter: offline stale room from cache; join by token; host actions hidden
for members; full-room error surfaces the typed message.

## Acceptance mapping (brief)

Concurrent joins ≤ `max_slots` (row lock) · unauthorized cannot inspect
membership (403) · rotation invalidates old link · attendees check in via
Track Records only · online-only mutations, stale offline read · report/block
with admin queue. Deferred: Pages preview, App Links, Messenger preview.
