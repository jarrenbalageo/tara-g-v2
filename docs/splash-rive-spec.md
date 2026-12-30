# Splash-screen logo animation: Rive spec

For the engineer building the splash in Rive and wiring it into the Flutter app. Written for TaraG, who builds the Rive file.

**Logo.** This spec does not design the logo. Treat the logo as a placeholder asset slot: **logo.svg, supplied by Jarren**. Every logo part named below is a placeholder that gets replaced with Jarren's artwork. Do not redraw, restyle, or re-letter it.

**Labels.** **[Spec]** means a Notion spec page states it. **[Skill]** means it comes from the gamified design skill (itself a design proposal). **[Proposal]** means this document proposes it and Jarren has not confirmed it.

## 1. Purpose and constraints

**Purpose [Proposal].** Show a short branded moment while the app starts, then hand off to the first screen. The splash is presentation only. It never decides where the app goes or when data is ready; the app tells it.

| Constraint | Source |
| --- | --- |
| Cold start under 3 seconds on a budget Android phone with about 3 GB RAM that is a few years old. | [Spec] Main page › Release 1; Platform foundation › Performance budget and strings |
| Install size under about 50 MB on that phone. | [Spec] Main page › Release 1; Platform foundation › Performance budget and strings |
| Client is Flutter. | [Spec] Main page › Architecture |
| Animation never decides business outcomes. Animation never calculates progress, rank, capacity, or rewards. | [Spec] Main page › Readable timeline; Rive experience › Objective |
| Missing assets never block the feature action. | [Spec] Rive experience › Acceptance |
| One-shot triggers fire once per domain event. | [Spec] Rive experience › Acceptance |
| Reduced-motion settings are honoured. | [Spec] Rive experience › Acceptance |
| Keep Rive animations light, tested on the budget Android phone. | [Spec] Rive experience › Light animations |
| Rive experience is Release 3, sequence 16, and lands after each feature's domain flow works. Rive CLI is installed (Planning, Done). | [Spec] Feature timeline; Rive CLI setup |
| Reduced motion in the design system: replace movement with a 120 ms cross-fade, skip count-ups, show final values at once. | [Skill] §3.11 |

**Not in the spec:** a splash screen, a .riv file-size target, the rive package version, and native launch-screen settings. Everything about those below is a [Proposal].

**Proposed budgets [Proposal]**
- The splash must never add waiting time after the app is ready, beyond its short outro. See §4.4.
- splash.riv: **150 KB or less**, vector only, no embedded raster images, no embedded fonts, no audio. This keeps it a small share of the ~50 MB install budget.
- Keep the object count low (under about 30 shapes) so the first frame renders quickly on the budget phone.

## 2. Artboard

| Item | Value | Label |
| --- | --- | --- |
| Artboard name | `Splash` | [Proposal] |
| Size | 390 × 844 (portrait) | [Proposal] |
| Fit across phone sizes | `Fit.cover` with `Alignment.center`. The background fills the screen; the centre content keeps its proportions and is cropped at the edges on unusual aspect ratios. | [Proposal] |
| Background, light | `bg` #F4F0ED, object `bg_fill` | [Skill] §3.1 palette (neutral base) |
| Background, dark | `bg` #12110F, object `bg_fill` | [Skill] §3.1 palette (neutral base) |
| Safe area | Keep all content inside the centre 280 × 480 box (55 px side margins, content centred vertically). Nothing important within 48 px of any artboard edge. | [Proposal] |
| Centre content box | Logo group centred at (195, 400), max 200 × 200 for the mark plus wordmark. | [Proposal] |

**Theme [Proposal].** Use one artboard. Drive colours through a boolean input `darkMode` (see §4), or, if the Rive file uses data binding, a boolean view-model property `darkMode`. Bind `bg_fill` and the themed fills to it. Do not ship two .riv files.

**Native launch screen [Proposal].** Set the Android and iOS native launch background to the same colours (#F4F0ED light, #12110F dark) so there is no colour flash before Flutter draws the splash.

## 3. Layers and objects

Back to front. Every name is exact and case-sensitive.

| # | Object name | Type | What it is | Required |
| --- | --- | --- | --- | --- |
| 1 | `bg_fill` | Rectangle, full artboard | Background, themed | Yes |
| 2 | `contour_lines` | Group of open stroked paths (1 px), each with a trim path | Topographic contour lines behind the logo, `contour` #E6E2DF light / #242220 dark. Decorative; exclude from semantics. Replaces the earlier sun glow. | Yes |
| 3 | `summit_dot` | Small ellipse | Accent summit marker at the peak beside the flag, `accent` #F683F6 light and dark. Decorative non-text dot only. | Optional |
| 4 | `trail_line` | Open path with stroke, trim path | Dashed trail climbing toward the summit, `ink-muted` #5C5B59 light / #B5B1AC dark | Optional |
| 5 | `logo_group` | Group | Holds the placeholder logo | Yes |
| 6 | `logo_mark` | Group inside `logo_group` | Placeholder for the mountain mark in logo.svg | Yes |
| 7 | `logo_wordmark` | Group inside `logo_group` | Placeholder for the wordmark in logo.svg | Yes, if the logo has a wordmark |
| 8 | `summit_flag_pole` | Line | Flag pole at the top of the mark, `ink` #12110E light / #F4F0ED dark | Yes |
| 9 | `summit_flag` | Shape | Flag cloth, `ink` #12110E light / #F4F0ED dark | Yes |
| 10 | `splash_root` | Group | Parent of 2–9, used for the outro scale and fade | Yes |

**Logo placeholder rules**
- Import logo.svg as-is into `logo_mark` and `logo_wordmark`. Keep its colours, shapes and proportions.
- If Jarren's logo.svg is a single flat shape, keep it as `logo_mark` and leave `logo_wordmark` empty. Animate `logo_group` as a whole.
- If the logo already contains a flag, do not add `summit_flag` or `summit_dot` on top of it. Ask Jarren before changing the logo.
- Keep the logo's own colours. The neutral palette applies to the splash objects around it, not to the logo artwork.
- Convert any text in the SVG to outlines so no font is embedded.

**Style [Skill].** Editorial outdoor / technical editorial: neutral base, near-black ink, one bright accent. The reference is direction only: don't copy the OUTSIDE brand, wordmark, or its photos.

**Colours used (light / dark) [Skill] §3.1:** bg #F4F0ED / #12110F, ink #12110E / #F4F0ED, ink-muted #5C5B59 / #B5B1AC, contour #E6E2DF / #242220, accent #F683F6 / #F683F6.

**Accent [Skill] §3.1.** `accent` #F683F6 is decorative on the splash: a non-text summit dot only. Do not use it for the flag, wordmark, trail, or any text. Do not introduce pine green, sunrise orange, or gold.

**Contours [Skill] §3.8.** Thin 1 px lines in `contour`, no fills, decorative only. Never draw maps, coordinates, or GPS evidence into the splash.

## 4. State machine

**Name:** `SplashSM`. Set it as the default state machine of the `Splash` artboard.

### 4.1 Inputs

Use these exact names. Inputs are deprecated in favour of data binding in rive Flutter 0.14+, but still work; see §7.

| Input | Type | Default | Set by | Meaning |
| --- | --- | --- | --- | --- |
| `isReady` | Boolean | false | App | The app has finished startup work and the first screen can show. |
| `reducedMotion` | Boolean | false | App | The OS reduced-motion setting is on. |
| `darkMode` | Boolean | false | App | Use dark colours. |
| `introDone` | Trigger | – | Rive (listener or event at the end of Intro) | Optional. Lets the app know the intro finished. |
| `exitDone` | Trigger | – | Rive, at the end of Outro | The app navigates away when this fires. |

If the file uses data binding instead, create a view model `SplashVM` with boolean properties `isReady`, `reducedMotion`, `darkMode`, and trigger properties `introDone`, `exitDone`. Same names, same meaning.

### 4.2 States

| State | Animation | Plays |
| --- | --- | --- |
| Entry | – | Goes to `Intro` if `reducedMotion` is false, else `ReducedIntro`. |
| `Intro` | `intro` | Once, 900 ms. |
| `Idle` | `idle_loop` | Loops while waiting for `isReady`. |
| `Outro` | `outro` | Once, 200 ms. |
| `ReducedIntro` | `reduced_intro` | Once, 120 ms cross-fade. |
| `ReducedHold` | `reduced_hold` | Static final frame. |
| `ReducedOutro` | `reduced_outro` | Once, 120 ms cross-fade out. |
| `Done` | – | Holds the last (empty background) frame until the app navigates. |

### 4.3 Transitions

| From | To | Condition | Duration |
| --- | --- | --- | --- |
| Entry | `Intro` | `reducedMotion` == false | 0 ms |
| Entry | `ReducedIntro` | `reducedMotion` == true | 0 ms |
| `Intro` | `Outro` | Exit time 100% AND `isReady` == true | 0 ms |
| `Intro` | `Idle` | Exit time 100% AND `isReady` == false | 0 ms |
| `Idle` | `Outro` | `isReady` == true | 0 ms |
| `Outro` | `Done` | Exit time 100% (fires `exitDone`) | 0 ms |
| `ReducedIntro` | `ReducedOutro` | Exit time 100% AND `isReady` == true | 0 ms |
| `ReducedIntro` | `ReducedHold` | Exit time 100% AND `isReady` == false | 0 ms |
| `ReducedHold` | `ReducedOutro` | `isReady` == true | 0 ms |
| `ReducedOutro` | `Done` | Exit time 100% (fires `exitDone`) | 0 ms |

Set `darkMode` before the first frame; it has no transitions.

### 4.4 App timing: ready signal, navigation, min and max

All times below are [Proposal].

- **Ready signal.** The app sets `isReady = true` when startup work needed for the first screen is done (for example the local Drift store is open and the session is restored). The splash never decides readiness itself.
- **Minimum display time.** The intro length: 900 ms normally, 120 ms with reduced motion. If the app is ready earlier, the intro still finishes, then Outro plays. This avoids a flash of a half-drawn logo.
- **Navigation.** The app navigates to the first screen when `exitDone` fires, or when its own fallback timer fires, whichever comes first.
- **Maximum added wait.** After `isReady`, the splash adds at most the rest of the intro plus the outro: **1,100 ms** normally (900 + 200), **240 ms** with reduced motion (120 + 120).
- **Hard cap.** If `exitDone` has not fired **1,500 ms after `isReady`**, the app navigates anyway. This covers a stuck state machine.
- **Slow startup.** If the app is not ready, `Idle` keeps looping. The splash does not navigate on its own and does not hide a startup failure; the app handles errors.
- **Cold-start budget.** The spec's cold start under 3 seconds [Spec] is measured by the app. Measure cold start with and without the splash on the budget phone, and confirm the splash does not push it over.

## 5. Timelines

Motion tokens [Skill] §3.11: motion-fast 120 ms, motion-base 200 ms, motion-slow 320 ms (includes contour draw-on), motion-celebrate 900 ms max. Easings [Skill] §3.11: ease-standard cubic-bezier(0.2, 0, 0, 1); ease-enter cubic-bezier(0, 0, 0, 1); ease-exit cubic-bezier(0.3, 0, 1, 1); ease-celebrate cubic-bezier(0.34, 1.56, 0.64, 1). In Rive, set each keyframe's interpolation to Cubic and enter these values.

Build at 60 fps. Times are milliseconds from the start of each animation.

The intro follows the skill celebration language [Skill] §3.11: contour lines draw on, a small `accent` summit dot appears at the peak, and the flag mark is `ink`. The splash is a branded start moment, not a scored check-in, so it does not count up points or fill monthly progress.

### 5.1 `intro` (900 ms, one-shot)

| Time (ms) | Object | Property | From → To | Easing |
| --- | --- | --- | --- | --- |
| 0 | `contour_lines` | Trim end (each path) | 0% | – |
| 0 | `contour_lines` | Opacity | 0% | – |
| 0 → 320 | `contour_lines` | Trim end (each path) | 0% → 100% | ease-enter |
| 0 → 320 | `contour_lines` | Opacity | 0% → 100% | ease-enter |
| 0 | `summit_dot` | Opacity / Scale | 0% / 0% | – |
| 80 → 400 | `summit_dot` | Opacity | 0% → 100% | ease-enter |
| 80 → 400 | `summit_dot` | Scale | 0% → 100% | ease-enter |
| 0 | `trail_line` | Trim end | 0% | – |
| 120 → 640 | `trail_line` | Trim end | 0% → 100% | ease-standard |
| 0 | `logo_mark` | Opacity | 0% | – |
| 0 | `logo_mark` | Scale | 92% | – |
| 120 → 520 | `logo_mark` | Opacity | 0% → 100% | ease-enter |
| 120 → 520 | `logo_mark` | Scale | 92% → 100% | ease-standard |
| 0 | `logo_wordmark` | Opacity / Y | 0% / +12 px | – |
| 400 → 720 | `logo_wordmark` | Opacity | 0% → 100% | ease-enter |
| 400 → 720 | `logo_wordmark` | Y | +12 px → 0 px | ease-enter |
| 0 | `summit_flag_pole` | Opacity | 0% | – |
| 480 → 600 | `summit_flag_pole` | Opacity | 0% → 100% | ease-enter |
| 0 | `summit_flag` | Scale X (origin at pole) | 0% | – |
| 560 → 900 | `summit_flag` | Scale X (origin at pole) | 0% → 100% | ease-celebrate |

Total intro: **900 ms**, the motion-celebrate maximum.

### 5.2 `idle_loop` (2,400 ms, loop)

Starts from the intro's end frame, so the loop joins without a jump.

| Time (ms) | Object | Property | From → To | Easing |
| --- | --- | --- | --- | --- |
| 0 → 1200 | `contour_lines` | Opacity | 100% → 80% | ease-standard |
| 1200 → 2400 | `contour_lines` | Opacity | 80% → 100% | ease-standard |
| 0 → 1200 | `summit_flag` | Rotation | 0° → 3° | ease-standard |
| 1200 → 2400 | `summit_flag` | Rotation | 3° → 0° | ease-standard |

Keep the loop subtle. Do not loop the logo itself.

### 5.3 `outro` (200 ms, one-shot)

| Time (ms) | Object | Property | From → To | Easing |
| --- | --- | --- | --- | --- |
| 0 → 200 | `splash_root` | Opacity | 100% → 0% | ease-exit |
| 0 → 200 | `splash_root` | Scale | 100% → 104% | ease-exit |

`bg_fill` stays opaque until the app navigates.

## 6. Reduced-motion variant

- No movement, scaling, rotation, or trim animation. Cross-fade only [Skill] §3.11.
- `reduced_intro` (120 ms): `splash_root` opacity 0% → 100%, linear. All objects are already in their intro end positions.
- `reduced_hold`: static final frame. No loop.
- `reduced_outro` (120 ms): `splash_root` opacity 100% → 0%, linear. No scale.
- If `reducedMotion` changes to true during `Intro` or `Idle`, jump to `ReducedHold`. [Proposal]

| Time (ms) | Object | Property | From → To | Easing |
| --- | --- | --- | --- | --- |
| 0 → 120 (`reduced_intro`) | `splash_root` | Opacity | 0% → 100% | Linear |
| 0 → 120 (`reduced_outro`) | `splash_root` | Opacity | 100% → 0% | Linear |

## 7. Flutter integration notes

**Package version.** The spec does not name a rive package version. Check `mobile/pubspec.yaml` first. The notes below cover both APIs. As of rive 0.14, `StateMachineController` was removed in favour of `RiveWidgetController` and `StateMachine`, and from 0.14.0-dev.14 the state machine input accessors are deprecated in favour of data binding (source: rive changelog and migration guide on pub.dev / rive.app).

**Startup [Proposal]**
1. Call `RiveNative.init()` before using Rive (required from 0.14). On 0.15 it returns a result: handle `RiveRendererUnavailable` by using `Factory.flutter`, and `RiveNativeInitFailed` by showing the static fallback.
2. Preload: decode `assets/rive/splash.riv` once at startup and keep the `File`. Do not load it from the network.
3. Read `MediaQuery.disableAnimations` (or `platformDispatcher.accessibilityFeatures.disableAnimations` before the first frame) and the platform brightness. Set `reducedMotion` and `darkMode` before the first frame.

**Widget**
- Use `RiveWidgetBuilder` with the preloaded file, artboard `Splash`, state machine `SplashSM`, `fit: Fit.cover`, `alignment: Alignment.center`.
- While loading, and on any load error, show the static fallback (below).

**Inputs, rive < 0.14 (`StateMachineController`)**
```dart
final controller = StateMachineController.fromArtboard(artboard, 'SplashSM')!;
artboard.addController(controller);
final isReady = controller.findInput<bool>('isReady') as SMIBool;
final reducedMotion = controller.findInput<bool>('reducedMotion') as SMIBool;
final darkMode = controller.findInput<bool>('darkMode') as SMIBool;
```

**Inputs, rive ≥ 0.14 (`RiveWidgetController`)**
```dart
final sm = controller.stateMachine;
// Input accessors are deprecated since 0.14.0-dev.14 but still available.
final isReady = sm.boolean('isReady');
final reducedMotion = sm.boolean('reducedMotion');
final darkMode = sm.boolean('darkMode');
```
If the file uses data binding, set the `SplashVM` properties with the same names instead.

- Names must match exactly: `Splash`, `SplashSM`, `isReady`, `reducedMotion`, `darkMode`, `introDone`, `exitDone`. If an input is missing (null), log it and use the static fallback.
- Listen for `exitDone` to navigate. Also start the 1,500 ms hard-cap timer when `isReady` becomes true.

**Fallback if the .riv fails to load or Rive cannot start [Spec rule: missing assets never block the feature action]**
- Show a static image of logo.svg, centred, on `bg` (#F4F0ED light / #12110F dark).
- Hold it until the app is ready, then navigate. No animation.
- Never block startup on the splash asset.

**Assets [Proposal]**
- `assets/rive/splash.riv`
- `assets/logo/logo.svg` (supplied by Jarren), or a PNG export of it for the fallback.

## 8. Acceptance checklist

- [ ] Artboard `Splash`, 390 × 844, state machine `SplashSM` set as default.
- [ ] Logo is Jarren's logo.svg, unchanged. Placeholder parts are named `logo_group`, `logo_mark`, `logo_wordmark`.
- [ ] All objects use the names in §3.
- [ ] Inputs or view-model properties use the exact names in §4.1.
- [ ] Light background #F4F0ED and dark background #12110F, switched by `darkMode`.
- [ ] `contour_lines` draws on during the intro; no pine green, sunrise orange, gold, or sun glow remains.
- [ ] `summit_dot` uses `accent` as a decorative non-text marker only; flag and wordmark stay `ink`.
- [ ] Contour strokes are 1 px in `contour`; no maps, coordinates, or GPS evidence.
- [ ] Content stays inside the centre safe area on small and tall phones with `Fit.cover`.
- [ ] `intro` lasts 900 ms and follows the §5.1 keyframes and easings.
- [ ] `idle_loop` joins the intro end frame without a jump.
- [ ] `outro` lasts 200 ms; `exitDone` fires at its end.
- [ ] With `reducedMotion` true, only 120 ms cross-fades play, and there is no loop.
- [ ] Transitions match §4.3, including the `isReady` conditions.
- [ ] The splash adds no more than 1,100 ms after `isReady` (240 ms with reduced motion), and the 1,500 ms hard cap navigates anyway.
- [ ] If splash.riv is missing or fails to load, the static logo shows and startup continues.
- [ ] splash.riv is 150 KB or less, with no raster images, fonts, or audio. [Proposal]
- [ ] Cold start stays under 3 seconds and install stays under about 50 MB on the budget Android test phone. [Spec]
- [ ] Native launch background matches the splash background, with no colour flash. [Proposal]
