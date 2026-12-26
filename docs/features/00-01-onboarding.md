# Onboarding

## Outcome
Explain the core loop, capture only preferences that improve the first result,
then hand off to registration. Keep it skippable and under one minute.

## Flow
1. Show the four actions: discover, organize, conquer, compare.
2. Select preferred destination categories and difficulty levels.
3. Optionally choose a home region. Home region is profile info and is not
   used for scoring.
4. Continue to registration or sign in.

Do not request location or notification permission here. Ask at the moment a
user starts a location-dependent or notification-dependent action. Avoid
taglines, helper paragraphs, carousels, and mandatory preference questions.

## State and persistence
- Before authentication, store selections locally in one draft.
- After registration/sign-in, sync the draft once and clear it locally.
- Returning authenticated users skip onboarding when `completed_at` exists.
- Users can edit every captured preference from profile settings.
- Database owner: `database/schema/00-01-onboarding.sql`.
- Offline: the draft is local-first. Sync after authentication; see
  [Offline-first architecture](00-03-offline-first.md).

## Flutter slice
- Onboarding Cubit owns current step and local draft.
- Domain use cases: load draft, save draft, complete after authentication.
- Registration accepts the draft through a typed route argument; UI widgets do
  not call storage or HTTP directly.

## Failure states
Local write failure, preference sync failure, and interrupted flow. Entry to the
app must not be blocked by preference sync; retry it idempotently after login.

## Acceptance criteria
- Skip reaches authentication without writing fake preferences.
- Relaunch restores the unfinished local step.
- Successful authentication syncs one preference set and clears the draft.
- No platform permission dialog appears during onboarding.
- Launch copy is plain English and comes from the shared localization source.
- A new user sees the consent screen at registration, after onboarding.
- Privacy-safe analytics record onboarding completion. Target is at least 60%.

## Tests
- Cubit tests for next/back/skip/restore/complete.
- Widget tests for keyboard, screen reader order, and small screens.
- API test for idempotent preference replacement.
