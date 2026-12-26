# Onboarding Climb Redesign

Date: 2026-12-26
Status: approved
Supersedes the illustration, copy, layout, and motion sections of
[Onboarding Design Pass](2026-12-26-onboarding-design-pass.md).
The [domain flow](2026-12-26-onboarding-design.md) is unchanged, except that
the "Skip region" button is gone.

## Concept

One mountain fills the screen. Each Continue climbs higher.

| Step | Scene | Content |
| --- | --- | --- |
| 1 | Valley before dawn, drifting mist | Discover, Organize, Conquer, Compare as waypoints on a trail |
| 2 | Mid-slope, warming sky | "What do you climb?", category and difficulty chips |
| 3 | Near the summit, sun cresting | "Where's home?", region chips |
| Auth | Summit in full light | Register and Sign in labels, no forms |

## Decisions

- The scene is drawn in Flutter (`OnboardingScene`). Onboarding no longer loads
  the Rive asset.
- No tagline. The approved tagline was dropped.
- No "Skip region". Tapping the chosen region again clears it, and Continue
  works with nothing selected.
- Skip and Back stay at the top. Continue is full width at the bottom.
- The step marker is a small trail that ends in a peak.

## Motion

| Moment | Duration |
| --- | --- |
| Climb between steps | 700 ms, a camera move, so longer than `motion-slow` |
| Trail and waypoints on step 1 | 1200 ms, once |
| Content reveal | 320 ms each, 30 ms stagger |
| Chip select | 200 ms |
| Reduced motion | 120 ms cross-fade, still scene, no mist |

Motion never blocks Continue, Back, or Skip.
