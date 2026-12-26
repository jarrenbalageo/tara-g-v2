# Onboarding Design Pass

Date: 2026-12-26  
Status: approved  
Sources:
- [Onboarding domain spec](2026-12-26-onboarding-design.md)
- [Rive experience contracts](../../features/08-rive-experience.md)
- Notion: [Onboarding](https://app.notion.com/p/4410f6163d558143911ec5501c8d5b15)
- Notion: [Rive experience](https://app.notion.com/p/4410f6163d5581ce9517ca4af44ea31f)
- Rive file: [TaraG](https://editor.rive.app/file/tarag/2823111)

## Goal

Apply the onboarding visual system after the domain flow already works. Keep
the skippable local-draft flow, restore, and placeholder-auth handoff unchanged.
Rive draws presentation-only ridgelines. Flutter owns copy, controls, and the
draft.

This pass does not ship Login forms, preference sync, consent, analytics, or
celebration motion.

## Decisions

| Topic | Choice |
| --- | --- |
| Copy | Tagline plus Discover, Organize, Conquer, Compare |
| Illustration | Rive `OnboardingRidgeline` with a static Flutter fallback |
| Ownership | Flutter owns Skip, Continue, Back, chips, regions, and the draft |
| Theme | Notion onboarding tokens on onboarding and placeholder auth |
| Motion | 200 ms step change; 120 ms cross-fade when reduced motion is on |
| Rive source | Author the asset in the open TaraG Rive file, then export `.riv` |
| Domain flow | Unchanged from the approved onboarding domain spec |

The domain spec banned taglines. This pass adds the Notion tagline because that
choice was approved for the design pass.

## Architecture

```
OnboardingPage / PlaceholderAuthPage
  -> OnboardingCubit (unchanged)
  -> OnboardingRidgeline widget
       -> Rive ViewModel: step, isDark, reducedMotion
       -> static ridge fallback if load fails
```

- UI still talks only to `OnboardingCubit`.
- The Rive widget never reads Drift, HTTP, or skip/complete outcomes.
- Missing, slow, or corrupt Rive assets never block Continue or Skip.
- `rive_native` initializes once at startup.

## Copy

Step 1 shows this tagline, then the four labels:

`Discover trails, plan your trip, reach the summit, and see where you stand.`

Skip stays visible on every step. No extra helper paragraphs or carousels.
All strings come from `mobile/lib/l10n/app_en.arb`.

## Screens

1. Core loop: tagline, four labels, ridgeline, step indicator, Continue, Skip.
2. Preferences: quieter ridgeline, category and difficulty chips, Back,
   Continue, Skip.
3. Home region: quieter ridgeline, region list, Skip region, Back, Continue,
   Skip.
4. Placeholder auth: Register and Sign in labels on the same tokens. No forms.

Back keeps the draft. Skip never fills empty preferences. No location or
notification permission dialog.

## Rive asset

Author in the TaraG file. Export `mobile/assets/rive/onboarding_ridgeline.riv`.

| Item | Rule |
| --- | --- |
| Artboard | `OnboardingRidgeline`, 393×220 |
| State machine | `OnboardingRidgelineSM` |
| ViewModel | `step` number 1–3, `isDark` boolean, `reducedMotion` boolean |
| Size | Vector only, under 50 KB, no rasters |
| Step 1 | Layered ridgeline as the climb |
| Steps 2–3 | Quieter ridge so chips and regions stay readable |
| Idle | Low-contrast mist drift |
| Reduced motion | Static ridge, no drift |
| Celebration | None |

Flutter maps Cubit `currentStep` 1–3 and theme/reduced-motion into the
ViewModel. Cubit step 4 is the auth handoff; Rive is not shown there.
Rive never decides the next step.

## Tokens

Light / dark:

- bg `#F6F4EE` / `#0F1512`
- text `#1B2420` / `#EEF2EE`
- primary `#1F5E45` / `#6FC79B`
- on-primary `#FFFFFF` / `#0B1F15`
- primary-soft `#DDEBE3` / `#1E3A2C`
- accent `#9C4708` / `#F2A35E` for illustration highlights

Follow the system light/dark setting. Do not add a theme toggle in this pass.

## Motion

- Step changes use 200 ms.
- Reduced motion uses a 120 ms cross-fade and a static ridge.
- No celebration, count-up, or summit-flag plant on onboarding.

## Fallback

If the `.riv` file is missing or fails to load, draw a static Flutter ridge
using the same tokens. The current step, Continue, and Skip stay usable.

## Errors

- Local draft errors stay as in the domain spec: typed cache failure, current
  step remains, the app still opens.
- Rive load failure is silent to the flow: show the fallback ridge.
- Placeholder auth still makes no network calls.

## Tests

- Widget: tagline and four labels on step 1; Skip on every step; step
  indicator; small screen; no permission dialogs.
- Widget: missing Rive asset still shows Continue and Skip.
- Adapter: Cubit step, theme, and reduced motion map to ViewModel values.
- Existing onboarding, Flutter, and Laravel tests still pass.

## Out of scope

- Register/login forms, consent, Google/Apple, tokens
- Preference sync API and outbox upload
- Profile editing
- Analytics SDK
- Summit celebration, badge unlock, or other later Rive assets
- Restyling Platform foundation placeholder home
- Marking Platform foundation or Offline-first Done
- Marking Onboarding Status Done
