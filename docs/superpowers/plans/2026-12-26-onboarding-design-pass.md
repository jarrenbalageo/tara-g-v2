# Onboarding Design Pass Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Apply the approved onboarding visual system: tagline, tokens, step indicator, and a presentation-only Rive ridgeline with a static fallback, without changing skip, draft restore, or placeholder-auth handoff.

**Architecture:** Flutter owns copy, controls, and the draft through the existing `OnboardingCubit`. A new `OnboardingRidgeline` widget maps Cubit step, theme brightness, and reduced motion onto a Rive ViewModel. If the `.riv` asset is missing or fails to load, a static Flutter ridge is shown and Continue/Skip stay usable. Theme tokens apply to onboarding and placeholder auth only.

**Tech Stack:** Flutter 3.50.3, Dart 3.14.3, flutter_bloc Cubit, GetIt, `rive` ^0.15.0 (pulls `rive_native`), existing localization, Rive MCP against the open TaraG file.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-26-onboarding-design-pass.md`
- Domain flow stays as in `docs/superpowers/specs/2026-12-26-onboarding-design.md`
- Tagline: `Discover trails, plan your trip, reach the summit, and see where you stand.`
- Skip stays visible on every onboarding step
- Skip never fills empty fields with default preferences
- No location or notification permission dialogs
- Launch copy is plain English from `mobile/lib/l10n/app_en.arb`
- UI and Cubits never call HTTP or SQLite directly
- Rive never decides the next step, skip, or complete
- Missing, slow, or corrupt Rive assets never block Continue or Skip
- Tokens light/dark: bg `#F6F4EE`/`#0F1512`, text `#1B2420`/`#EEF2EE`, primary `#1F5E45`/`#6FC79B`, on-primary `#FFFFFF`/`#0B1F15`, primary-soft `#DDEBE3`/`#1E3A2C`, accent `#9C4708`/`#F2A35E`
- Motion: 200 ms step change; 120 ms cross-fade when reduced motion is on
- Follow system light/dark. No theme toggle
- Do not restyle Platform foundation placeholder home
- Do not ship Login forms, consent, preference sync, analytics, or celebration motion
- Do not mark Platform foundation, Offline-first, or Onboarding Status Done
- Every HTTP call uses try/catch; this pass makes no HTTP calls
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Keep the Rive desktop app open while authoring. TaraG file: `https://editor.rive.app/file/tarag/2823111`

## File map

Create:

- `mobile/lib/core/theme/tarag_colors.dart`
- `mobile/lib/core/theme/tarag_theme.dart`
- `mobile/lib/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart`
- `mobile/lib/features/onboarding/presentation/widgets/onboarding_ridge_fallback.dart`
- `mobile/lib/features/onboarding/presentation/widgets/onboarding_ridgeline.dart`
- `mobile/lib/features/onboarding/presentation/widgets/onboarding_step_indicator.dart`
- `mobile/assets/rive/onboarding_ridgeline.riv`
- `mobile/test/core/tarag_theme_test.dart`
- `mobile/test/features/onboarding/onboarding_ridgeline_inputs_test.dart`
- `mobile/test/features/onboarding/onboarding_ridgeline_test.dart`

Modify:

- `mobile/pubspec.yaml`
- `mobile/lib/main.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/lib/features/onboarding/presentation/pages/onboarding_page.dart`
- `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`
- `mobile/test/features/onboarding/onboarding_page_test.dart`
- `mobile/test/l10n/app_localizations_test.dart`
- `mobile/test/widget_test.dart`

Do not modify Cubit, repository, Drift, router handoff rules, or Laravel.

---

### Task 1: Theme tokens

**Files:**
- Create: `mobile/lib/core/theme/tarag_colors.dart`
- Create: `mobile/lib/core/theme/tarag_theme.dart`
- Create: `mobile/test/core/tarag_theme_test.dart`
- Modify: `mobile/lib/main.dart`

**Interfaces:**
- Consumes: none
- Produces: `TaragColors.light`, `TaragColors.dark`, `TaragTheme.light()`, `TaragTheme.dark()`. `TaragApp` uses `theme`, `darkTheme`, and `themeMode: ThemeMode.system`.

- [ ] **Step 1: Write the failing test**

Create `mobile/test/core/tarag_theme_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';

void main() {
  test('light tokens match the onboarding spec', () {
    expect(TaragColors.light.bg, const Color(0xFFF6F4EE));
    expect(TaragColors.light.text, const Color(0xFF1B2420));
    expect(TaragColors.light.primary, const Color(0xFF1F5E45));
    expect(TaragColors.light.onPrimary, const Color(0xFFFFFFFF));
    expect(TaragColors.light.primarySoft, const Color(0xFFDDEBE3));
    expect(TaragColors.light.accent, const Color(0xFF9C4708));
  });

  test('dark tokens match the onboarding spec', () {
    expect(TaragColors.dark.bg, const Color(0xFF0F1512));
    expect(TaragColors.dark.text, const Color(0xFFEEF2EE));
    expect(TaragColors.dark.primary, const Color(0xFF6FC79B));
    expect(TaragColors.dark.onPrimary, const Color(0xFF0B1F15));
    expect(TaragColors.dark.primarySoft, const Color(0xFF1E3A2C));
    expect(TaragColors.dark.accent, const Color(0xFFF2A35E));
  });

  test('themes use token backgrounds', () {
    expect(TaragTheme.light().scaffoldBackgroundColor, TaragColors.light.bg);
    expect(TaragTheme.dark().scaffoldBackgroundColor, TaragColors.dark.bg);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/tarag_theme_test.dart
```

Expected: FAIL with missing `tarag_colors.dart` / `tarag_theme.dart`

- [ ] **Step 3: Write minimal implementation**

Create `mobile/lib/core/theme/tarag_colors.dart`:

```dart
import 'package:material_ui/material_ui.dart';

class TaragColors {
  const TaragColors({
    required this.bg,
    required this.text,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
  });

  final Color bg;
  final Color text;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color accent;

  static const light = TaragColors(
    bg: Color(0xFFF6F4EE),
    text: Color(0xFF1B2420),
    primary: Color(0xFF1F5E45),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDDEBE3),
    accent: Color(0xFF9C4708),
  );

  static const dark = TaragColors(
    bg: Color(0xFF0F1512),
    text: Color(0xFFEEF2EE),
    primary: Color(0xFF6FC79B),
    onPrimary: Color(0xFF0B1F15),
    primarySoft: Color(0xFF1E3A2C),
    accent: Color(0xFFF2A35E),
  );

  static TaragColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
```

Create `mobile/lib/core/theme/tarag_theme.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class TaragTheme {
  static ThemeData light() => _theme(TaragColors.light, Brightness.light);

  static ThemeData dark() => _theme(TaragColors.dark, Brightness.dark);

  static ThemeData _theme(TaragColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.accent,
      onSecondary: colors.onPrimary,
      error: const Color(0xFFB3261E),
      onError: const Color(0xFFFFFFFF),
      surface: colors.bg,
      onSurface: colors.text,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
      ),
    );
  }
}
```

In `mobile/lib/main.dart`, import the theme and set:

```dart
theme: TaragTheme.light(),
darkTheme: TaragTheme.dark(),
themeMode: ThemeMode.system,
```

Do not add a theme toggle. Do not restyle placeholder home beyond inherited Material defaults.

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/tarag_theme_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 2: Tagline copy

**Files:**
- Modify: `mobile/lib/l10n/app_en.arb`
- Modify: `mobile/test/l10n/app_localizations_test.dart`
- Modify: `mobile/lib/features/onboarding/presentation/pages/onboarding_page.dart`

**Interfaces:**
- Consumes: generated `AppLocalizations`
- Produces: `l10n.onboardingTagline` with the spec sentence

- [ ] **Step 1: Write the failing test**

In `mobile/test/l10n/app_localizations_test.dart`, after pumping the app, add:

```dart
expect(
  find.text(
    'Discover trails, plan your trip, reach the summit, and see where you stand.',
  ),
  findsOneWidget,
);
```

Keep the existing `Discover` assertion.

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/l10n/app_localizations_test.dart
```

Expected: FAIL, tagline not found

- [ ] **Step 3: Write minimal implementation**

Add to `mobile/lib/l10n/app_en.arb`:

```json
"onboardingTagline": "Discover trails, plan your trip, reach the summit, and see where you stand."
```

Run:

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter gen-l10n
```

In `onboarding_page.dart` step 1 `ListView` children, put the tagline above the four labels:

```dart
Text(l10n.onboardingTagline),
Text(l10n.discover),
Text(l10n.organize),
Text(l10n.conquer),
Text(l10n.compare),
```

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/l10n/app_localizations_test.dart test/features/onboarding/onboarding_page_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 3: Author and export the Rive ridgeline

**Files:**
- Create: `mobile/assets/rive/onboarding_ridgeline.riv`
- Modify: `mobile/pubspec.yaml`

**Interfaces:**
- Consumes: open TaraG Rive file via MCP namespace `user-rive`
- Produces: artboard `OnboardingRidgeline` 393×220, state machine `OnboardingRidgelineSM`, ViewModel properties `step` number, `isDark` boolean, `reducedMotion` boolean; exported `.riv` under 50 KB

Keep the Rive desktop app open. If MCP reports no file context, stop and ask the user to open TaraG.

- [ ] **Step 1: Confirm the TaraG file is open**

Call `session_info`. Expected: `activeFileName` is `TaraG`.

- [ ] **Step 2: Create the artboard and ViewModel**

Call `open_file_editor` with `createArtboard`:

```json
{"command":"createArtboard","data":{"createArtboard":[{"name":"OnboardingRidgeline","width":393,"height":220}]}}
```

Call `viewmodel_editor` `createViewModels`:

```json
{
  "command": "createViewModels",
  "data": {
    "createViewModels": {
      "viewModels": [
        {
          "name": "OnboardingRidgelineVM",
          "viewModelProperties": [
            {"name": "step", "propertyType": "number"},
            {"name": "isDark", "propertyType": "boolean"},
            {"name": "reducedMotion", "propertyType": "boolean"}
          ]
        }
      ]
    }
  }
}
```

Create a default instance, bind it to artboard `OnboardingRidgeline`, and set default `step` to `1`, `isDark` to `false`, `reducedMotion` to `false`.

- [ ] **Step 3: Draw vector ridgelines**

Focus artboard `OnboardingRidgeline`. Set the artboard fill to `#F6F4EE`.

Use `path_editor` `createShapes` for three layered ridges. Path commands are local to each shape. Each filled path ends with `close`. Example back ridge:

```json
{
  "command": "createShapes",
  "data": {
    "createShapes": {
      "shapes": [
        {
          "name": "RidgeBack",
          "x": 0,
          "y": 0,
          "paints": [{"paintType": "fill", "color": "#DDEBE3"}],
          "paths": [
            {
              "name": "RidgeBackPath",
              "commands": [
                {"commandType": "moveTo", "x": 0, "y": 150},
                {"commandType": "lineTo", "x": 70, "y": 96},
                {"commandType": "lineTo", "x": 140, "y": 128},
                {"commandType": "lineTo", "x": 220, "y": 72},
                {"commandType": "lineTo", "x": 310, "y": 118},
                {"commandType": "lineTo", "x": 393, "y": 88},
                {"commandType": "lineTo", "x": 393, "y": 220},
                {"commandType": "lineTo", "x": 0, "y": 220},
                {"commandType": "close"}
              ]
            }
          ]
        }
      ]
    }
  }
}
```

Add `RidgeMid` in `#1F5E45` and `RidgeFront` in `#1B2420` with lower peaks. Add one accent stroke or small peak mark in `#9C4708`. Add two mist ellipses with `createParametricShapes` at low opacity. No rasters, no text, no buttons.

Bind ridge fills so `isDark` swaps to the dark token set. Bind `step` so step 1 uses the full climb and steps 2–3 lower contrast / quieter peaks. Bind `reducedMotion` so mist opacity is 0 and mist x does not animate.

- [ ] **Step 4: Motion**

Rename the default timeline to `IdleMist`. Key mist x over 2000 ms as a loop when `reducedMotion` is false. Keep one state machine. Rename it to `OnboardingRidgelineSM`. No celebration layer.

Capture the artboard and confirm ridges are visible. Run `validate_structure`.

- [ ] **Step 5: Export**

```bash
mkdir -p /Users/shelbydarlabalageo/Projects/taraG/mobile/assets/rive
```

Call `export_file` with `format: "riv"` and `destination: "/Users/shelbydarlabalageo/Projects/taraG/mobile/assets/rive"`. The exporter names the file from the document (`TaraG.riv`) and will not overwrite. Rename the written file to `onboarding_ridgeline.riv`.

```bash
ls -l /Users/shelbydarlabalageo/Projects/taraG/mobile/assets/rive/onboarding_ridgeline.riv
```

Expected: file exists and size is under 51200 bytes.

Add to `mobile/pubspec.yaml` under `flutter:`:

```yaml
  assets:
    - assets/rive/onboarding_ridgeline.riv
```

- [ ] **Step 6: Commit**

Skip unless the user asks.

---

### Task 4: Input adapter

**Files:**
- Create: `mobile/lib/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart`
- Create: `mobile/test/features/onboarding/onboarding_ridgeline_inputs_test.dart`

**Interfaces:**
- Consumes: Cubit `currentStep`, `Brightness`, `MediaQuery.disableAnimations`
- Produces:

```dart
class OnboardingRidgelineInputs {
  const OnboardingRidgelineInputs({
    required this.step,
    required this.isDark,
    required this.reducedMotion,
  });

  final double step;
  final bool isDark;
  final bool reducedMotion;

  factory OnboardingRidgelineInputs.from({
    required int currentStep,
    required Brightness brightness,
    required bool disableAnimations,
  });
}
```

- [ ] **Step 1: Write the failing test**

Create `mobile/test/features/onboarding/onboarding_ridgeline_inputs_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart';

void main() {
  test('maps step 1 light motion', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 1,
      brightness: Brightness.light,
      disableAnimations: false,
    );
    expect(inputs.step, 1);
    expect(inputs.isDark, isFalse);
    expect(inputs.reducedMotion, isFalse);
  });

  test('clamps step 4 to 3 and maps dark reduced motion', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 4,
      brightness: Brightness.dark,
      disableAnimations: true,
    );
    expect(inputs.step, 3);
    expect(inputs.isDark, isTrue);
    expect(inputs.reducedMotion, isTrue);
  });

  test('clamps step 0 to 1', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 0,
      brightness: Brightness.light,
      disableAnimations: false,
    );
    expect(inputs.step, 1);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_ridgeline_inputs_test.dart
```

Expected: FAIL, library missing

- [ ] **Step 3: Write minimal implementation**

Create `mobile/lib/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart`:

```dart
import 'package:material_ui/material_ui.dart';

class OnboardingRidgelineInputs {
  const OnboardingRidgelineInputs({
    required this.step,
    required this.isDark,
    required this.reducedMotion,
  });

  final double step;
  final bool isDark;
  final bool reducedMotion;

  factory OnboardingRidgelineInputs.from({
    required int currentStep,
    required Brightness brightness,
    required bool disableAnimations,
  }) {
    final clamped = currentStep < 1 ? 1 : (currentStep > 3 ? 3 : currentStep);
    return OnboardingRidgelineInputs(
      step: clamped.toDouble(),
      isDark: brightness == Brightness.dark,
      reducedMotion: disableAnimations,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_ridgeline_inputs_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 5: Ridgeline widget and fallback

**Files:**
- Create: `mobile/lib/features/onboarding/presentation/widgets/onboarding_ridge_fallback.dart`
- Create: `mobile/lib/features/onboarding/presentation/widgets/onboarding_ridgeline.dart`
- Create: `mobile/test/features/onboarding/onboarding_ridgeline_test.dart`
- Modify: `mobile/pubspec.yaml`
- Modify: `mobile/lib/main.dart`

**Interfaces:**
- Consumes: `OnboardingRidgelineInputs`, `TaragColors`, asset `assets/rive/onboarding_ridgeline.riv`
- Produces: `OnboardingRidgeline({required int step})` that shows Rive when load succeeds and `OnboardingRidgeFallback` otherwise. Continue/Skip are not part of this widget.

- [ ] **Step 1: Write the failing test**

Create `mobile/test/features/onboarding/onboarding_ridgeline_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_ridge_fallback.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_ridgeline.dart';

void main() {
  testWidgets('missing asset shows fallback ridge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TaragTheme.light(),
        home: const Scaffold(
          body: OnboardingRidgeline(
            step: 1,
            assetPath: 'assets/rive/missing.riv',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(OnboardingRidgeFallback), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_ridgeline_test.dart
```

Expected: FAIL, widgets missing

- [ ] **Step 3: Write minimal implementation**

Add dependency in `mobile/pubspec.yaml`:

```yaml
  rive: ^0.15.0
```

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter pub get
```

In `main.dart`, after `WidgetsFlutterBinding.ensureInitialized()`:

```dart
await RiveNative.init();
```

Ignore a failed init; the widget fallback covers it. Import `package:rive/rive.dart`.

Create `onboarding_ridge_fallback.dart` as a `CustomPaint` 220 px tall that draws three ridge polygons using `TaragColors.of(context)` (`primarySoft`, `primary`, `text`) plus an accent peak mark. No labels.

Create `onboarding_ridgeline.dart`:

- Constructor: `OnboardingRidgeline({super.key, required this.step, this.assetPath = 'assets/rive/onboarding_ridgeline.riv'})`
- Build inputs with `OnboardingRidgelineInputs.from(currentStep: step, brightness: Theme.of(context).brightness, disableAnimations: MediaQuery.disableAnimationsOf(context))`
- Use `FileLoader.fromAsset(assetPath, riveFactory: Factory.rive)` and dispose it
- `RiveWidgetBuilder` with `artboardSelector: ArtboardSelector.byName('OnboardingRidgeline')`, `stateMachineSelector: StateMachineSelector.byName('OnboardingRidgelineSM')`, `dataBind: DataBind.auto()`
- On `RiveLoaded`, write ViewModel `step`, `isDark`, `reducedMotion`
- `RiveLoading` and `RiveFailed` both return `OnboardingRidgeFallback`
- Height 220

If `RiveNative` is unavailable in widget tests, the missing-asset path must still show the fallback without throwing.

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_ridgeline_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 6: Restyle onboarding and placeholder auth

**Files:**
- Create: `mobile/lib/features/onboarding/presentation/widgets/onboarding_step_indicator.dart`
- Modify: `mobile/lib/features/onboarding/presentation/pages/onboarding_page.dart`
- Modify: `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`
- Modify: `mobile/test/features/onboarding/onboarding_page_test.dart`
- Modify: `mobile/test/widget_test.dart`

**Interfaces:**
- Consumes: Tasks 1–5, existing `OnboardingCubit`
- Produces: restyled onboarding with tagline, four labels, ridgeline, 3-dot step indicator, Skip/Continue/Back; placeholder auth on the same tokens

- [ ] **Step 1: Write the failing tests**

In `mobile/test/features/onboarding/onboarding_page_test.dart`:

1. Change `pumpApp` to wrap with reduced motion so idle Rive motion cannot hang `pumpAndSettle`:

```dart
await tester.pumpWidget(
  MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: const TaragApp(),
  ),
);
```

Do the same in tests that call `tester.pumpWidget(const TaragApp())` directly, and in `widget_test.dart` / `app_localizations_test.dart`.

2. Add:

```dart
testWidgets('step 1 shows tagline, labels, skip, and step indicator', (tester) async {
  await pumpApp(tester);
  expect(
    find.text(
      'Discover trails, plan your trip, reach the summit, and see where you stand.',
    ),
    findsOneWidget,
  );
  expect(find.text('Discover'), findsOneWidget);
  expect(find.text('Organize'), findsOneWidget);
  expect(find.text('Conquer'), findsOneWidget);
  expect(find.text('Compare'), findsOneWidget);
  expect(find.text('Skip'), findsOneWidget);
  expect(find.byKey(const Key('onboarding-step-indicator')), findsOneWidget);
  expect(find.byType(AlertDialog), findsNothing);
});

testWidgets('missing rive asset still shows Continue and Skip', (tester) async {
  await pumpApp(tester);
  expect(find.text('Continue'), findsOneWidget);
  expect(find.text('Skip'), findsOneWidget);
});
```

Keep existing skip, continue, back, restore, and permission tests.

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_page_test.dart
```

Expected: FAIL on missing tagline and/or step indicator key

- [ ] **Step 3: Write minimal implementation**

Create `onboarding_step_indicator.dart`: a row of 3 circles keyed `onboarding-step-indicator`. Active step uses `TaragColors.primary`; others use `primarySoft`. No numeric labels.

Update `onboarding_page.dart`:

- Keep Cubit wiring, Skip in the app bar, Continue/Back behavior
- Body column: optional failure text, `OnboardingRidgeline(step: state.draft.currentStep)`, step indicator, expanded step body, nav bar
- Step 1: tagline then the four labels
- Steps 2–3: existing chips and region list
- Wrap step body in `AnimatedSwitcher` with duration `Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 120 : 200)`
- Chip selected color: `primarySoft`

Update `placeholder_auth_page.dart` to use the themed scaffold. Keep Register and Sign in labels only. No forms.

- [ ] **Step 4: Run tests to verify they pass**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_page_test.dart test/widget_test.dart test/l10n/app_localizations_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 7: Design-pass acceptance smoke

**Files:**
- Test: existing Flutter and Laravel suites

**Interfaces:**
- Consumes: Tasks 1–6
- Produces: evidence that the design pass acceptance passed

- [ ] **Step 1: Analyze and run Flutter tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter analyze
flutter test
```

Expected: no issues, all tests PASS

- [ ] **Step 2: Run Laravel tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test
```

Expected: PASS

- [ ] **Step 3: Confirm out-of-scope items are absent**

Search `mobile/lib` for register form fields, consent, `/auth/register`, and analytics. Expected: none of those ship in this pass.

Search `mobile/lib/features/onboarding` for HTTP or Drift imports in presentation widgets. Expected: none.

- [ ] **Step 4: Confirm acceptance checklist**

- Tagline and four labels show on step 1
- Skip stays on every step and still writes no fake preferences
- Relaunch still restores the unfinished step
- Missing Rive asset still shows Continue and Skip
- No platform permission dialog during onboarding
- Placeholder auth still has Register and Sign in labels only
- Cubit step, theme, and reduced motion map to ViewModel values
- Onboarding Status stays In progress

- [ ] **Step 5: Hot reload if the Flutter app is running**

If a Dart Tooling Daemon session is connected, hot reload. Otherwise skip.

- [ ] **Step 6: Commit**

Skip unless the user asks.
