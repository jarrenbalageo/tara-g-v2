# Onboarding Design

Date: 2026-12-26  
Status: approved for spec review  
Sources:
- [Onboarding brief](../../features/00-01-onboarding.md)
- [Offline-first brief](../../features/00-03-offline-first.md)
- [PostgreSQL onboarding contract](../../../database/schema/00-01-onboarding.sql)
- [Profile home region contract](../../../database/schema/00-foundation.sql)
- [Local store contract](../../../database/local/schema.sql)
- Notion: [Onboarding](https://app.notion.com/p/4410f6163d558143911ec5501c8d5b15)
- Notion: [Rive experience](https://app.notion.com/p/4410f6163d5581ce9517ca4af44ea31f)

## Goal

Ship skippable onboarding that stores one local draft, restores the unfinished
step after relaunch, and hands off to a placeholder auth page. Keep the flow
under one minute. Do not request location or notification permission.

This slice does not ship Rive, register/login forms, consent, tokens,
preference sync APIs, profile editing, or analytics.

Rive stays on the original plan: presentation-only polish after each feature's
domain flow works.

## Decisions

| Topic | Choice |
| --- | --- |
| Scope | Full skippable flow and local draft. Continue/Skip open placeholder auth |
| Architecture | Feature-first Clean Architecture, Onboarding Cubit, GetIt |
| Persistence | One Drift draft row. No outbox until a user is authenticated |
| Auth handoff | Placeholder page with Register and Sign in labels only |
| Server sync | Waits for Login and registration |
| Rive | Out of this slice |
| Language | Plain English from the shared localization source |

## Architecture

```
UI (onboarding screens)
  -> OnboardingCubit
    -> load / save / skip / complete use cases
      -> OnboardingRepository
        -> Drift onboarding_drafts
  -> AppRouter
    -> PlaceholderAuthPage
```

- UI talks only to `OnboardingCubit`.
- Cubit owns step, selections, skip, restore, and handoff.
- Repository reads and writes the local draft. Tokens stay in secure storage.
- Unauthenticated launch opens onboarding when the draft is unfinished.
- A finished local draft opens placeholder auth. Server `completed_at` is
  written later, after auth.

## Flow

1. Core loop: Discover, Organize, Conquer, Compare. Continue goes to step 2.
   Skip is available on every step. Skip never fills empty fields with default
   preferences. Already saved selections stay in the draft.
2. Preferences: multi-select categories `peak`, `trail`, `camp`, `viewpoint`,
   `waterfall`, `landmark` and difficulties `minor`, `major`, `technical`.
   Empty selection is allowed.
3. Home region: optional PSGC list from `user_profiles.home_region`, plus Skip
   region. Home region is not used for scoring.
4. Handoff: Continue or Skip opens placeholder auth. No forms, consent, or
   permission dialogs.

Back returns to the previous step and keeps the draft. No taglines, helper
paragraphs, or carousels.

## Local draft

Add `onboarding_drafts` to `database/local/schema.sql` and Drift.

| Column | Rule |
| --- | --- |
| `id` | Single row, `'local'` |
| `current_step` | 1–4 |
| `categories` | JSON list |
| `difficulties` | JSON list |
| `home_region` | Nullable PSGC value |
| `completed_locally` | 0 or 1 |
| `updated_at` | UTC ISO-8601 |

- Continue and Back write the draft.
- Skip on any step sets `completed_locally`. Empty fields stay empty.
- Continue on step 4 sets `completed_locally` with the saved selections.
- Skip region leaves `home_region` null.
- Invalid restored step falls back to 1.
- Bump Drift `schemaVersion` and migrate existing installs.

## Errors

- Local read/write failure maps to a typed cache failure. The current step
  stays on screen. The app still opens.
- Placeholder auth makes no network calls.

## Tests

- Cubit: next, back, skip, restore, complete, skip without fake preferences.
- Repository: save/load draft in memory Drift.
- Widget: step order, Skip, small screen, no permission dialogs.
- Existing Flutter and Laravel tests still pass.

## Out of scope

- Rive assets and `rive_native`
- Register/login, consent, Google/Apple, tokens
- Preference sync API and outbox upload
- Profile editing
- Analytics SDK
- Marking Platform foundation or Offline-first Done
