# Login and Registration

## Outcome
Provide focused registration, sign-in, password reset, sign-out, and session
restoration forms without mixing authentication state into feature Blocs.

## Forms and API
- Registration: display name, email, password, password confirmation, accepted
  terms version, location and summit-evidence consent, optional onboarding
  preference draft.
- Login: email and password, Google on Android and iOS, and Sign in with Apple
  on iOS.
- Release 2: mobile number plus OTP. Not in Release 1.
- Password reset: request link, validate token, set new password.
- API: `/auth/register`, `/auth/login`, `/auth/forgot-password`,
  `/auth/reset-password`, `/auth/logout`, `/auth/logout-all`, `/me`,
  `/auth/google`, `/auth/apple`.

Use server-side validation, generic credential/reset responses, rate limits,
email verification, password hashing, token rotation, and token revocation.
Never log passwords, reset tokens, access tokens, or full request bodies.

## Flutter slice
- Auth Bloc owns unauthenticated, submitting, authenticated, and typed failure
  states; form widgets own only ephemeral field/visibility state.
- Repository stores access tokens in platform secure storage.
- Every HTTP operation uses `try/catch`; failures map to field errors or a
  concise form-level error.
- Disable duplicate submits while a request is active and preserve safe input.

## Data
- Identity/profile: `database/schema/00-foundation.sql`.
- Tokens/resets/social identities: `database/schema/00-02-authentication.sql`.
- Social-only users may have a null password. Email stays unique when present.
- Schema change: nullable `users.email` / `users.password_hash`,
  `user_auth_identities` for Google and Apple, and
  `users.location_evidence_consent_at`.
- Synced preferences: `database/schema/00-01-onboarding.sql`.

## Acceptance criteria
- Registration creates one user/profile and syncs onboarding atomically.
- Invalid credentials do not reveal whether an email exists.
- Password reset revokes existing access tokens.
- Sign-out revokes the current token; sign-out-all revokes every token.
- Session restoration routes without flashing authenticated screens.
- Login, registration, and password reset stay online-only. A cached session
  may reopen the app, but credential writes never queue offline.
- Release 1: a user can register and sign in with Google on Android and iOS.
- Release 1: iOS offers Sign in with Apple next to Google.
- Existing email and password flows still pass.
- Google and Apple errors do not reveal whether an account exists.
- Release 1: registration shows a consent screen covering location and summit
  evidence before the account is created. The privacy notice is linked.
- Release 1: a user can delete their account in the app, and a web deletion
  link exists.
- Release 2: phone OTP, rate limits, E.164 storage, and phone recovery.
- Release 2: a Google or Apple sign-in that matches an existing verified email
  asks the user to confirm and link, and creates no duplicate account.

## Tests
- Laravel feature tests for validation, rate limits, token revocation, generic
  reset responses, and onboarding transaction rollback.
- Bloc tests for each submit path and session restoration.
- Widget tests for autofill, password visibility, keyboard submit, and errors.
