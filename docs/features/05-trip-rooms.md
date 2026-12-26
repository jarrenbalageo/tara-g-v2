# Trip Rooms

## Outcome
Let a host schedule a destination, share an expiring invitation, enforce room
capacity, and record attendance without awarding unverified points.

## Domain rules
- Status flow: `open → locked → completed` or `open|locked → cancelled`.
- The host is a member and occupies one slot.
- Joining locks the room row and checks capacity inside one transaction.
- Store only an invite-token digest; raw tokens appear once in share links.
- Invite links are web URLs on Cloudflare Pages:
  `https://<project>.pages.dev/join/...`. Do not use Firebase Dynamic Links.
  The Pages project name is still unset, so App Links files cannot be
  published yet. Pick the project name before Release 2. A custom domain can
  be attached later.
- Members can report or block a host or another member. Reports go to the
  admin review queue.
- Link previews show title, destination, date, host display name, and host
  photo. Never show phone, email, or exact meetup point.
- Add-ons are room-scoped and selections are normalized.
- Completion records attendance; it never silently creates check-ins.

## API and events
- Create/update/cancel/complete room; join/leave; list members/add-ons; confirm
  attendance; rotate invite.
- Broadcast member count, room status, and add-on availability only to the
  authorized room channel. REST remains authoritative.

## Implementation slice
- Laravel: room aggregate service, policies, transaction-safe membership,
  expiring invite middleware, events and queued notifications.
- Flutter: room Bloc, join flow, member/add-on views, reconnect/refetch logic.
- Database owner: `database/schema/05-trip-rooms.sql`.
- Schema change: `trip_room_reports` for member reports. Invite host, expiry,
  and digest stay on `trip_rooms`. Blocks reuse `user_blocks`.

## Failure states
Expired/invalid invite, full/locked/cancelled room, duplicate join, host leave,
realtime disconnect. On reconnect, refetch the room instead of replaying events.

## Acceptance criteria
- Concurrent joins never exceed `max_slots`.
- Unauthorized users cannot inspect room membership.
- Invite rotation immediately invalidates the previous link.
- Attendees create their own manual or GPS check-in through Track Records.
- Join, leave, capacity, and invite actions stay online-only. The last fetched
  room may be shown offline as stale.
- Messenger preview shows destination, date, host display name, and photo, and
  no private details or precise GPS.
- Preview and invite page never show host phone, email, or exact meetup point.
- Invite links use `https://<project>.pages.dev` and serve the Android App
  Links file there.
- Messenger in-app browser shows the invite.
- Android with the app installed opens the Trip Room. iOS Universal Links wait
  for the iOS launch.
- Without the app, the page shows the invite and how to get the app.
- Expired or rotated invites show that the invite is no longer valid.
- Invite joins still cannot exceed max slots or create duplicate membership.
- A Trip Room member can report or block a host or another member, and reports
  appear in the admin queue.

## Tests
- Database concurrency test for the final slot.
- State-transition and policy unit tests.
- API tests for token expiry/rotation and response-field safety.
- Bloc tests for reconnect, full room, and status transitions.
