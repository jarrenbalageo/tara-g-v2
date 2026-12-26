# Login and Registration Design

Date: 2026-12-26  
Status: approved  
Sources:
- [Login and registration brief](../../features/00-02-authentication.md)
- [Onboarding brief](../../features/00-01-onboarding.md)
- [Onboarding design](2026-12-26-onboarding-design.md)
- [Onboarding climb design](2026-12-26-onboarding-climb-design.md)
- [Platform foundation design](2026-12-25-platform-foundation-design.md)
- [PostgreSQL foundation contract](../../../database/schema/00-foundation.sql)
- [PostgreSQL onboarding contract](../../../database/schema/00-01-onboarding.sql)
- [PostgreSQL authentication contract](../../../database/schema/00-02-authentication.sql)
- [Privacy and retention](../../ops/privacy-and-retention.md)
- Notion: [Login and registration](https://app.notion.com/p/4410f6163d5581138458d53c3e034ad4)
- Notion: [Onboarding](https://app.notion.com/p/4410f6163d558143911ec5501c8d5b15)

## Goal

Replace the placeholder Register / Sign in labels with real email and password
forms. A new user can register, give location and summit-evidence consent, and
land signed in. A returning user can sign in, restore a session, and sign out.
Registration and the first successful sign-in sync the local onboarding draft
once.

This slice does not ship Google, Apple, password reset, account deletion,
phone OTP, or account linking.

## Decisions

| Topic | Choice |
| --- | --- |
| Scope | Email/password register and sign-in, consent, onboarding sync, session restore, logout |
| Architecture | Laravel Sanctum personal access tokens. Flutter Auth Bloc, GetIt, feature-first Clean Architecture |
| Consent declined | No account. User can go back or open Sign in |
| Email verification | Send a verification email. Do not block sign-in or app use |
| Privacy notice | In-app page with the existing retention rules. No public URL in this slice |
| Terms | Registration requires accepting terms. Store `terms_accepted_at` and `terms_version` `2026-12-26` |
| Auth screens | Plain forms. No game layer, no climb scene |
| After auth | Placeholder home until Destination catalog ships |
| Password reset, Google, Apple, deletion | Later slices of this feature |

## Architecture

```
Launch
  -> AuthBloc.restore
    -> token in SecureTokenStore?
      -> GET /api/v1/me
        -> signed in: PlaceholderHome
        -> no/invalid token: onboarding or auth from local draft

Register / Sign in forms
  -> AuthBloc
    -> AuthRepository
      -> ApiClient POST /auth/register or /auth/login
      -> SecureTokenStore.write
      -> sync onboarding draft if needed
      -> clear local draft after successful sync
```

- UI talks only to `AuthBloc`.
- Auth Bloc owns unauthenticated, submitting, authenticated, and typed failure.
- Form widgets own only field text and password visibility.
- Tokens stay in `SecureTokenStore`. Never in Drift.
- Login, registration, and `/me` stay online-only. Credential writes never
  queue in the outbox.
- Every HTTP call uses `try/catch`. Failures map to field errors or one
  form-level error.

## Flow

1. Unauthenticated launch with an unfinished draft opens onboarding.
2. Finished or skipped onboarding opens the auth gate: Register and Sign in.
3. Register collects display name, email, password, and password confirmation.
4. Consent screen explains location and summit evidence, links the in-app
   privacy notice, and requires an explicit agree. Decline creates no account.
5. Successful register stores the token, syncs the onboarding draft, sends a
   verification email, and opens placeholder home.
6. Sign in collects email and password. Invalid credentials show one generic
   error. Success stores the token, syncs the draft if it has not synced, and
   opens placeholder home.
7. Launch with a stored token calls `/me`. A valid token opens placeholder
   home without flashing auth. A missing or revoked token clears storage and
   follows the unauthenticated path. If `/me` fails because the device is
   offline, keep the stored token and open placeholder home.
8. Sign out revokes the current token, clears storage, and opens the auth gate.

## API

Prefix: `/api/v1`. JSON errors stay `{ "code", "message", "request_id" }`.

| Method | Path | Auth | Result |
| --- | --- | --- | --- |
| POST | `/auth/register` | none | Create user, profile, consent, terms, onboarding sync, token |
| POST | `/auth/login` | none | Token, or generic `unauthenticated` |
| POST | `/auth/logout` | Sanctum | Revoke current token |
| GET | `/me` | Sanctum | Current user and profile |
| PUT | `/me/onboarding` | Sanctum | Replace preference set. Idempotent |

Register body:

- `display_name` (1–80)
- `email`
- `password`, `password_confirmation` (min 8)
- `location_evidence_consent` must be true
- `terms_accepted` must be true
- `terms_version` must be `2026-12-26`
- optional `onboarding`: `categories`, `difficulties`, `home_region`

Login body: `email`, `password`.

`/me` returns id, email, display name, home region, `email_verified_at`,
`location_evidence_consent_at`. Never return password hashes or tokens.

Rate-limit register and login. Never log passwords, tokens, or full bodies.

## Data

Laravel migrations, not bootstrap SQL on production.

- Foundation tables already exist, including nullable email and password hash
  and `location_evidence_consent_at`.
- Add `users.terms_accepted_at` and `users.terms_version`.
- Apply `user_onboarding_states`, `user_category_preferences`,
  `user_difficulty_preferences` from `00-01-onboarding.sql`.
- Sanctum `personal_access_tokens` already exists.
- `password_reset_tokens` and `user_auth_identities` wait for later slices.

Register runs in one transaction: user, profile, consent, terms, onboarding
rows, `completed_at`. If any step fails, create nothing.

Onboarding sync replaces the user's preference set. Empty lists stay empty.
Skip never invents preferences. A skipped or finished local draft still
syncs, including empty lists, and sets `completed_at`. Home region writes
`user_profiles.home_region`.

After a successful sync, delete the local Drift draft.

## Flutter

Create `mobile/lib/features/auth/` with domain, data, and presentation.

Screens:

- Auth gate: Register and Sign in
- Register form
- Consent
- Sign in form
- In-app privacy notice
- Placeholder home with Sign out

Keep the climb scene on onboarding only. Auth and consent use `bg`, `surface`,
`text`, `primary`, `border`, and `focus`. No celebration.

Launch routing lives in `AppRouter`. Restore must not flash placeholder home
before `/me` returns.

Copy comes from `mobile/lib/l10n/app_en.arb`. Plain English.

## Errors

| Case | Client |
| --- | --- |
| Validation | Field errors from the API |
| Wrong email or password | Generic "Email or password is incorrect." |
| Duplicate email | Same generic register failure. Do not say the email exists |
| Rate limited | "Too many attempts. Try again later." |
| Offline / timeout | Typed offline or timeout. Keep safe field values |
| `/me` 401 | Clear token, open auth gate |
| `/me` offline | Keep token, open placeholder home |
| Onboarding sync failure after register | Stay signed in. Retry sync. Do not roll back the account |
| Consent declined | No request. Stay on consent |

## Tests

Laravel:

- Register creates one user and profile, stores consent and terms, returns a token
- Register without consent or terms creates nothing
- Register with onboarding writes preferences and `completed_at`
- Register transaction rolls back if onboarding write fails
- Duplicate email does not reveal that the email exists
- Login succeeds; wrong password is generic
- Rate limit on register and login
- `/me` requires a valid token
- Logout revokes the current token
- `PUT /me/onboarding` replaces preferences idempotently
- Verification email is sent; unverified users can still call `/me`

Flutter:

- Auth Bloc: restore, register, login, logout, generic failure, sync retry
- Widget: register validation, consent required, privacy link, sign-in error,
  no permission dialogs
- Launch: valid token opens home; invalid token opens auth or onboarding;
  offline `/me` keeps the token and opens home
- Sign-in after skip syncs empty preferences and sets `completed_at`
- Existing onboarding, Flutter, and Laravel tests still pass

## Out of scope

- Google, Apple, password reset, logout-all, account deletion, web deletion link
- Phone OTP and account linking
- Destination catalog and authenticated feature screens
- Public privacy-notice URL and store listing
- Blocking the app on unverified email
- Analytics SDK
- Marking Onboarding or Login Status Done
