# Password Reset and Logout-All Design

Date: 2026-12-27  
Status: approved  
Sources:
- [Login and registration brief](../../features/00-02-authentication.md)
- [Login and registration design](2026-12-26-login-registration-design.md)
- [PostgreSQL authentication contract](../../../database/schema/00-02-authentication.sql)
- Notion: [Login and registration](https://app.notion.com/p/4410f6163d5581138458d53c3e034ad4)

## Goal

A signed-out user can request a password reset, enter the emailed token in the
app, set a new password, and sign in again. A successful reset revokes every
existing access token. The API can also revoke every token for the current
user. Logout-all has no app button until a settings screen exists.

This slice does not ship Google, Apple, account deletion, phone OTP, or
account linking.

## Decisions

| Topic | Choice |
| --- | --- |
| Scope | Password reset in the app, reset token revocation, logout-all API |
| Reset store | Laravel password broker. Update the schema contract to Laravel's `password_reset_tokens` shape |
| Reset completion | Email the broker token. The user enters email, token, and new password in the app |
| After reset | Return to Sign in. Do not issue a new access token |
| Forgot-password response | Always the same success. Do not reveal whether the email exists |
| Token lifetime | 60 minutes. Same-email resend waits 60 seconds |
| Logout-all UI | API only. Placeholder home keeps Sign out |
| Auth screens | Plain forms. No game layer, no climb scene |
| Google, Apple, deletion | Later slices of this feature |

## Architecture

```
Sign in
  -> Forgot password
    -> POST /api/v1/auth/forgot-password
      -> same success for every email
      -> if active user with password_hash: broker stores hash, emails token
    -> Reset password
      -> POST /api/v1/auth/reset-password
        -> valid: password_hash updated, reset row deleted, all Sanctum tokens revoked
        -> app opens Sign in

Authenticated client
  -> POST /api/v1/auth/logout-all
    -> every Sanctum token for that user is deleted
```

Keep Laravel Sanctum, the Flutter Auth Bloc, GetIt, and feature-first Clean
Architecture. Password reset stays on the existing Auth feature. Every HTTP
call uses `try/catch`.

`User` implements `CanResetPassword`, stores the hash in `password_hash`, and
sends a custom reset notification that emails the plaintext broker token.
Forgot-password and reset-password lowercase the email before lookup, matching
login. Only a non-deleted user whose `status` is not `suspended` or `deleted`
and whose `password_hash` is present may receive a token.

## API

`POST /api/v1/auth/forgot-password`

- Body: `email`
- Middleware: `throttle:auth` (5/min/IP)
- Success: `200` `{ "data": { "ok": true } }` for unknown, ineligible, and
  eligible emails
- Eligible user: create or replace the broker token and send the email
- Mail send failure: log user id and exception class only, still return success
- Broker throttle (60 seconds): still return the same success

`POST /api/v1/auth/reset-password`

- Body: `email`, `token`, `password`, `password_confirmation`
- Password: min 8, confirmed, same rule as register
- Middleware: `throttle:auth`
- Success: `200` `{ "data": { "ok": true } }`. No access token
- On success: set `password_hash`, delete the reset row, delete every
  `personal_access_tokens` row for that user
- Failure: `422` with message `Could not reset the password.` Do not say
  whether the email or token was wrong

`POST /api/v1/auth/logout-all`

- Middleware: `auth:sanctum`
- Success: `200` `{ "data": { "ok": true } }`
- Deletes every Sanctum token for the current user, including the current one

Never log passwords, reset tokens, access tokens, or full request bodies.

## Data

Laravel migrations, not bootstrap SQL on production.

Replace `password_reset_tokens` in
`database/schema/00-02-authentication.sql` with:

- `email` varchar primary key
- `token` varchar not null (hashed)
- `created_at` timestamptz nullable

`user_auth_identities` still waits for Google and Apple.

A new migration creates this table. Existing email/password tables stay.

## Flutter

Add two routes on the existing auth stack:

- `/auth/forgot-password` — email, Send
- `/auth/reset-password` — email, token, password, confirmation

Sign in shows Forgot password. After a successful forgot-password request,
the app opens the reset form and keeps the typed email. The forgot-password
screen shows `If that email can be reset, we sent a token.` After a successful
reset, the app opens Sign in.

Auth Bloc owns submitting and typed failure. Form widgets own field and
visibility state only. Reset calls never write `SecureTokenStore`. Copy comes
from `mobile/lib/l10n/app_en.arb`.

Logout-all is not added to placeholder home in this slice.

## Errors

| Case | Client |
| --- | --- |
| Validation | Field errors from the API |
| Forgot-password accepted | Same confirmation for every email |
| Bad or expired reset token | "Could not reset the password." |
| Rate limited | "Too many attempts. Try again later." |
| Offline / timeout | Typed offline or timeout. Keep safe field values |
| Logout-all without a token | `unauthenticated` |

## Tests

Laravel:

- Forgot-password returns the same success for unknown and known emails
- Known eligible email stores a hashed token and sends the notification
- Suspended, deleted, or passwordless users get success and no notification
- Mail failure still returns success
- Valid reset updates `password_hash`, deletes the reset row, and revokes
  every access token
- Invalid or expired token returns the generic reset error and changes nothing
- Forgot-password and reset-password are rate limited
- Logout-all revokes every token for the current user
- Existing register, login, logout, `/me`, and onboarding tests still pass

Flutter:

- Auth Bloc: forgot-password success, reset success, generic reset failure
- Widget: Sign in opens Forgot password; reset success opens Sign in
- Existing auth, onboarding, Flutter, and Laravel tests still pass

## Out of scope

- Google, Apple, account deletion, web deletion link
- Logout-all button or settings screen
- Phone OTP and account linking
- Deep links and a web reset form
- Blocking the app on unverified email
- Marking Onboarding or Login Status Done
