# Catalog Design Pass Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the shipped catalog list and detail with the editorial outdoor visual system without changing catalog domain behavior.

**Architecture:** Theme-first defaults in `TaragTheme` plus thin catalog widgets (`CatalogHeader`, `CatalogFilterChips`, `DestinationCard`, `DestinationBlob`, `DifficultyChip`, `StatusChip`). Pages keep their current Cubit/Bloc wiring, routes, cache, and error mapping. No API, repository, Drift, or route changes.

**Tech Stack:** Flutter, material_ui, flutter_bloc, existing `TaragColors` / `TaragTheme`, `app_en.arb`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-28-catalog-design-pass.md`
- Scope: restyle shipped list and detail. Blob placeholders with contour fallbacks. No map, search, real photos, closures, points, or Conquered/Visited
- Rows: name, difficulty chip, status chip, last-checked date
- Unknown status chip: `Status not recently checked`
- Filters: outlined pill chips in two horizontal rows
- Background: solid `bg` (`#F4F0ED` / `#12110F`); no contour wallpaper
- Architecture: theme-first `TaragTheme` plus thin catalog widgets under `features/catalog/presentation/widgets/`
- Photos: none yet. `sunken` blob plus contour-line drawing
- Copy: all strings from `mobile/lib/l10n/app_en.arb`. No taglines
- Motion: `120 ms` chip press; `Duration.zero` when reduced motion is on
- `statusVerified`: light `#3F5E4A`, dark `#9DB8A4`
- `statusNeutral`: light `#5C5B59`, dark `#B5B1AC`
- Do not use `accent` (`#F683F6`) for text or borders
- Unselected filter chips use `border`, not `hairline`
- Zero domain, API, Cubit, Bloc, repository, Drift, or routing behavior changes
- Do not import auth widgets into catalog
- Do not bundle a custom font
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Do not mark Destination catalog or Login Status Done
- Every HTTP call stays in try/catch (no HTTP changes in this pass)
- Launch copy is plain English
- Signed-in catalog proof in tests is `trails`, because onboarding already uses `Discover`

## File map

Create:

- `mobile/lib/features/catalog/presentation/widgets/catalog_header.dart`
- `mobile/lib/features/catalog/presentation/widgets/catalog_filter_chips.dart`
- `mobile/lib/features/catalog/presentation/widgets/destination_blob.dart`
- `mobile/lib/features/catalog/presentation/widgets/difficulty_chip.dart`
- `mobile/lib/features/catalog/presentation/widgets/status_chip.dart`
- `mobile/lib/features/catalog/presentation/widgets/destination_card.dart`
- `mobile/lib/features/catalog/presentation/catalog_format.dart`
- `mobile/test/features/catalog/catalog_widgets_test.dart`

Modify:

- `mobile/lib/core/theme/tarag_colors.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/lib/l10n/app_localizations.dart` (generated)
- `mobile/lib/l10n/app_localizations_en.dart` (generated)
- `mobile/lib/features/catalog/presentation/pages/catalog_list_page.dart`
- `mobile/lib/features/catalog/presentation/pages/destination_detail_page.dart`
- `mobile/test/core/tarag_theme_test.dart`
- `mobile/test/features/catalog/catalog_pages_test.dart`
- `mobile/test/features/auth/auth_pages_test.dart`

Do not modify Cubit, Bloc, repository, Drift, Laravel, or routing files.

---

### Task 1: Status tokens

**Files:**
- Modify: `mobile/lib/core/theme/tarag_colors.dart`
- Test: `mobile/test/core/tarag_theme_test.dart`

**Interfaces:**
- Consumes: existing `TaragColors` light/dark tokens, including `statusError`
- Produces: `TaragColors.statusVerified`, `TaragColors.statusNeutral`

- [ ] **Step 1: Write the failing tests**

Add to `mobile/test/core/tarag_theme_test.dart`:

```dart
  test('statusVerified and statusNeutral match the catalog design pass', () {
    expect(TaragColors.light.statusVerified, const Color(0xFF3F5E4A));
    expect(TaragColors.dark.statusVerified, const Color(0xFF9DB8A4));
    expect(TaragColors.light.statusNeutral, const Color(0xFF5C5B59));
    expect(TaragColors.dark.statusNeutral, const Color(0xFFB5B1AC));
  });
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/core/tarag_theme_test.dart`
Expected: FAIL — `statusVerified` is not defined

- [ ] **Step 3: Add the tokens**

In `TaragColors`, add constructor fields `required this.statusVerified` and `required this.statusNeutral`, plus:

```dart
  final Color statusVerified;
  final Color statusNeutral;
```

Light:

```dart
    statusVerified: Color(0xFF3F5E4A),
    statusNeutral: Color(0xFF5C5B59),
```

Dark:

```dart
    statusVerified: Color(0xFF9DB8A4),
    statusNeutral: Color(0xFFB5B1AC),
```

Leave every existing token unchanged, including `statusError`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/core/tarag_theme_test.dart`
Expected: PASS

Do not commit unless asked.

---

### Task 2: Catalog copy

**Files:**
- Modify: `mobile/lib/l10n/app_en.arb`
- Modify: `mobile/lib/l10n/app_localizations.dart` (generated)
- Modify: `mobile/lib/l10n/app_localizations_en.dart` (generated)
- Test: `mobile/test/l10n/app_localizations_test.dart`

**Interfaces:**
- Consumes: existing catalog arb keys
- Produces: `catalogTitlePrimary`, `catalogTitleSecondary`, `statusNotRecentlyChecked`, `statusOpen`, `statusClosed`

- [ ] **Step 1: Write the failing test**

Add to `mobile/test/l10n/app_localizations_test.dart`:

```dart
  testWidgets('catalog design pass strings are localized', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies(database: AppDatabase.memory());
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.text('Skip')),
    );
    expect(l10n.catalogTitlePrimary, 'Discover');
    expect(l10n.catalogTitleSecondary, 'trails');
    expect(l10n.statusNotRecentlyChecked, 'Status not recently checked');
    expect(l10n.statusOpen, 'Open');
    expect(l10n.statusClosed, 'Closed');
    expect(l10n.unknownValue, 'unknown');
  });
```

Add `import 'package:tarag/l10n/app_localizations.dart';` if it is missing.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd mobile && flutter test test/l10n/app_localizations_test.dart`
Expected: FAIL — getters are not defined

- [ ] **Step 3: Add arb strings and generate**

Add to `mobile/lib/l10n/app_en.arb` after `allDifficulties`:

```json
  "catalogTitlePrimary": "Discover",
  "catalogTitleSecondary": "trails",
  "statusNotRecentlyChecked": "Status not recently checked",
  "statusOpen": "Open",
  "statusClosed": "Closed",
```

Keep `catalogTitle`, `unknownValue`, category, difficulty, All, Yes, No, empty, not found, offline, and timeout strings.

Run: `cd mobile && flutter gen-l10n`
Expected: generated files include the new getters

- [ ] **Step 4: Run test to verify it passes**

Run: `cd mobile && flutter test test/l10n/app_localizations_test.dart`
Expected: PASS

Do not commit unless asked.

---

### Task 3: Header, blob, difficulty chip, status chip

**Files:**
- Create: `mobile/lib/features/catalog/presentation/catalog_format.dart`
- Create: `mobile/lib/features/catalog/presentation/widgets/catalog_header.dart`
- Create: `mobile/lib/features/catalog/presentation/widgets/destination_blob.dart`
- Create: `mobile/lib/features/catalog/presentation/widgets/difficulty_chip.dart`
- Create: `mobile/lib/features/catalog/presentation/widgets/status_chip.dart`
- Test: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: `TaragColors.statusVerified` / `statusNeutral` / `statusError`; l10n keys from Task 2
- Produces:
  - `CatalogHeader({required String primary, required String secondary})`
  - `DestinationBlob({required String destinationId, double? width = 72, double height = 72})`
  - `DifficultyChip({required String difficulty})`
  - `StatusChip({required String status})`
  - `catalogMono(TaragColors colors, {Color? color})`
  - `catalogDateLabel(AppLocalizations l10n, String? iso)`

- [ ] **Step 1: Write the failing widget tests**

Create `mobile/test/features/catalog/catalog_widgets_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:tarag/features/catalog/presentation/widgets/destination_blob.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/l10n/app_localizations.dart';

Widget _app(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: TaragTheme.light(),
    darkTheme: TaragTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('CatalogHeader shows two-tone lines and one semantics header',
      (tester) async {
    await tester.pumpWidget(
      _app(const CatalogHeader(primary: 'Discover', secondary: 'trails')),
    );
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('trails'), findsOneWidget);
    expect(find.bySemanticsLabel('Discover trails'), findsOneWidget);
  });

  testWidgets('DestinationBlob is a 72 square placeholder', (tester) async {
    await tester.pumpWidget(
      _app(const DestinationBlob(destinationId: 'pulag')),
    );
    final size = tester.getSize(find.byType(DestinationBlob));
    expect(size, const Size(72, 72));
  });

  testWidgets('DifficultyChip repeats terrain icons by difficulty',
      (tester) async {
    await tester.pumpWidget(_app(const DifficultyChip(difficulty: 'major')));
    expect(find.byIcon(Icons.terrain), findsNWidgets(2));
    expect(find.text('MAJOR'), findsOneWidget);
  });

  testWidgets('StatusChip pairs icon and label for open, closed, unknown',
      (tester) async {
    await tester.pumpWidget(_app(const StatusChip(status: 'open')));
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.text('OPEN'), findsOneWidget);

    await tester.pumpWidget(_app(const StatusChip(status: 'closed')));
    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    expect(find.text('CLOSED'), findsOneWidget);

    await tester.pumpWidget(_app(const StatusChip(status: 'unknown')));
    expect(find.byIcon(Icons.help_outline), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.help_outline));
    expect(icon.color, TaragColors.light.statusNeutral);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_widgets_test.dart`
Expected: FAIL — widget libraries are missing

- [ ] **Step 3: Write the format helper and widgets**

Create `mobile/lib/features/catalog/presentation/catalog_format.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/l10n/app_localizations.dart';

TextStyle catalogMono(TaragColors colors, {Color? color}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.96,
    color: color ?? colors.inkMuted,
  );
}

String catalogDateLabel(AppLocalizations l10n, String? iso) {
  if (iso == null || iso.isEmpty) return l10n.unknownValue;
  return iso.length >= 10 ? iso.substring(0, 10) : iso;
}

String catalogCategoryLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'peak' => l10n.peak,
    'trail' => l10n.trail,
    'camp' => l10n.camp,
    'viewpoint' => l10n.viewpoint,
    'waterfall' => l10n.waterfall,
    'landmark' => l10n.landmark,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}

String catalogDifficultyLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'minor' => l10n.minor,
    'major' => l10n.major,
    'technical' => l10n.technical,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}
```

Create `mobile/lib/features/catalog/presentation/widgets/catalog_header.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class CatalogHeader extends StatelessWidget {
  const CatalogHeader({
    super.key,
    required this.primary,
    required this.secondary,
  });

  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final display = Theme.of(context).textTheme.displayMedium!;
    return Semantics(
      header: true,
      label: '$primary $secondary',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            primary,
            style: display.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            secondary,
            style: display.copyWith(
              color: colors.inkMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
```

Do not import auth widgets.

Create `mobile/lib/features/catalog/presentation/widgets/destination_blob.dart` with this widget. Scale `_blob` from the 100×100 viewBox to the laid-out size, clip with `ClipPath`, fill `sunken`, and paint three nested contour curves in `contour`. Path index is `destinationId.hashCode.abs() % 6`. Wrap with `ExcludeSemantics`. Do not animate.

```dart
class DestinationBlob extends StatelessWidget {
  const DestinationBlob({
    super.key,
    required this.destinationId,
    this.width = 72,
    this.height = 72,
  });

  final String destinationId;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(
              constraints.maxWidth.isFinite ? constraints.maxWidth : 72,
              height,
            );
            return ClipPath(
              clipper: _BlobClipper(
                destinationId.hashCode.abs() % 6,
                size,
              ),
              child: CustomPaint(
                painter: _ContourPainter(colors.contour),
                child: ColoredBox(color: colors.sunken),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

`_BlobClipper.getClip` returns `_blob(index)` transformed by `scale(size.width / 100, size.height / 100)`. `_ContourPainter` draws three nested ovals or cubics in `contour`.

Use these unit paths:

```dart
Path _blob(int index) {
  switch (index % 6) {
    case 0:
      return Path()
        ..moveTo(50, 4)
        ..cubicTo(78, 6, 96, 28, 94, 54)
        ..cubicTo(92, 82, 70, 98, 46, 96)
        ..cubicTo(20, 94, 4, 72, 8, 46)
        ..cubicTo(12, 20, 28, 2, 50, 4)
        ..close();
    case 1:
      return Path()
        ..moveTo(18, 28)
        ..cubicTo(28, 6, 72, 4, 88, 26)
        ..cubicTo(102, 46, 96, 78, 74, 90)
        ..cubicTo(50, 104, 16, 92, 8, 66)
        ..cubicTo(2, 46, 8, 40, 18, 28)
        ..close();
    case 2:
      return Path()
        ..moveTo(22, 12)
        ..cubicTo(48, 2, 86, 10, 92, 36)
        ..cubicTo(98, 62, 84, 92, 54, 94)
        ..cubicTo(24, 96, 4, 74, 8, 46)
        ..cubicTo(10, 26, 12, 18, 22, 12)
        ..close();
    case 3:
      return Path()
        ..moveTo(58, 6)
        ..cubicTo(86, 10, 98, 38, 90, 64)
        ..cubicTo(82, 90, 50, 100, 28, 88)
        ..cubicTo(6, 76, 2, 44, 16, 24)
        ..cubicTo(28, 8, 40, 4, 58, 6)
        ..close();
    case 4:
      return Path()
        ..moveTo(50, 8)
        ..cubicTo(70, 8, 94, 30, 90, 56)
        ..cubicTo(86, 84, 62, 96, 40, 90)
        ..cubicTo(16, 84, 6, 58, 14, 34)
        ..cubicTo(20, 16, 34, 8, 50, 8)
        ..close();
    default:
      return Path()
        ..addOval(const Rect.fromLTWH(6, 6, 88, 88));
  }
}
```

Create `difficulty_chip.dart`: `sunken` fill, pill radius, `ink` mono uppercase label from `catalogDifficultyLabel`, plus `Icons.terrain` (`14 px`, `ink`) repeated 1 / 2 / 3 times for minor / major / technical.

Create `status_chip.dart`: `surface` fill, `1 px` `hairline`, pill radius, icon `16 px` plus mono uppercase label.

| Status | Colour | Icon | Arb label |
| --- | --- | --- | --- |
| `open` | `statusVerified` | `Icons.check_circle_outline` | `statusOpen` |
| `closed` | `statusError` | `Icons.cancel_outlined` | `statusClosed` |
| anything else | `statusNeutral` | `Icons.help_outline` | `statusNotRecentlyChecked` |

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_widgets_test.dart`
Expected: PASS

Do not commit unless asked.

---

### Task 4: Filter chips and destination card

**Files:**
- Create: `mobile/lib/features/catalog/presentation/widgets/catalog_filter_chips.dart`
- Create: `mobile/lib/features/catalog/presentation/widgets/destination_card.dart`
- Modify: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: Task 3 widgets and `catalogDateLabel`
- Produces:
  - `CatalogFilterChips({required String? category, required String? difficulty, required ValueChanged<String?> onCategory, required ValueChanged<String?> onDifficulty})`
  - `DestinationCard({required Destination destination, required VoidCallback onTap})`

- [ ] **Step 1: Write the failing tests**

Add to `catalog_widgets_test.dart`:

```dart
  testWidgets('CatalogFilterChips select category and clear with All',
      (tester) async {
    String? category;
    String? difficulty;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            return CatalogFilterChips(
              category: category,
              difficulty: difficulty,
              onCategory: (value) => setState(() => category = value),
              onDifficulty: (value) => setState(() => difficulty = value),
            );
          },
        ),
      ),
    );
    expect(find.text('All'), findsNWidgets(2));
    await tester.tap(find.text('Viewpoint'));
    await tester.pump();
    expect(category, 'viewpoint');
    await tester.tap(find.text('All').first);
    await tester.pump();
    expect(category, isNull);
    await tester.tap(find.text('Technical'));
    await tester.pump();
    expect(difficulty, 'technical');
  });

  testWidgets('DestinationCard shows blob, chips, and last-checked date',
      (tester) async {
    const destination = Destination(
      id: '44444444-4444-4444-4444-444444444444',
      name: 'Mount Pinatubo',
      slug: 'mount-pinatubo',
      category: 'peak',
      difficulty: 'major',
      region: 'Region III',
      latitude: 15.142,
      longitude: 120.350,
      accessStatus: 'unknown',
      accessStatusCheckedAt: '2026-09-01T00:00:00Z',
    );
    var tapped = false;
    await tester.pumpWidget(
      _app(
        DestinationCard(
          destination: destination,
          onTap: () => tapped = true,
        ),
      ),
    );
    expect(find.byType(DestinationBlob), findsOneWidget);
    expect(find.text('Mount Pinatubo'), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
    expect(find.text('2026-09-01'), findsOneWidget);
    await tester.tap(find.text('Mount Pinatubo'));
    expect(tapped, isTrue);
  });
```

Import `Destination`, `CatalogFilterChips`, and `DestinationCard`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_widgets_test.dart`
Expected: FAIL — `CatalogFilterChips` and `DestinationCard` are missing

- [ ] **Step 3: Write the widgets**

`CatalogFilterChips`: two horizontal `SingleChildScrollView` rows.

Category values: `null`, `peak`, `trail`, `camp`, `viewpoint`, `waterfall`, `landmark`.
Difficulty values: `null`, `minor`, `major`, `technical`.

Each chip is a `Semantics(button: true, selected: ...)` wrapping an `InkWell` with min size `48 × 48`. Unselected: transparent, `1 px` `border`, `ink` `labelLarge`. Selected: `pill` fill, `onPill` label. Use `AnimatedContainer` with `Duration(milliseconds: 120)`, or `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is true.

`DestinationCard`: `Material` + `InkWell`, `surface` fill, `16` radius, `1 px` `hairline`, padding `16`, min height `48`. Row: `DestinationBlob(destinationId: destination.id)`, `12` gap, then name `titleMedium`, `DifficultyChip`, `StatusChip`, last-checked `catalogDateLabel` in `catalogMono`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_widgets_test.dart`
Expected: PASS

Do not commit unless asked.

---

### Task 5: Restyle catalog list

**Files:**
- Modify: `mobile/lib/features/catalog/presentation/pages/catalog_list_page.dart`
- Modify: `mobile/test/features/catalog/catalog_pages_test.dart`
- Modify: `mobile/test/features/auth/auth_pages_test.dart`

**Interfaces:**
- Consumes: Task 3–4 widgets; existing `CatalogListCubit` (`load`, `refresh`, `setCategory`, `setDifficulty`, `loadMore`)
- Produces: restyled list page. Cubit API unchanged

- [ ] **Step 1: Update list tests first**

In `catalog_pages_test.dart`, replace every signed-in `expect(find.text('Catalog'), findsOneWidget)` with `expect(find.text('trails'), findsOneWidget)`. Leave `find.text('Catalog'), findsNothing` assertions in place; they still pass because the old title is gone.

Replace the filter test body with:

```dart
    expect(find.byType(DropdownButton<String?>), findsNothing);
    expect(find.byType(CatalogFilterChips), findsOneWidget);

    await tester.ensureVisible(find.text('Viewpoint'));
    await tester.tap(find.text('Viewpoint'));
    await tester.pumpAndSettle();
    expect(find.text('Mines View Park'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsNothing);
    expect(queries.any((query) => query['category'] == 'viewpoint'), isTrue);

    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    expect(queries.last.containsKey('category'), isFalse);
```

Add:

```dart
  testWidgets('list cards show blob placeholders and Pinatubo stale status',
      (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    expect(find.byType(DestinationBlob), findsWidgets);
    expect(find.text('Mount Pinatubo'), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
  });
```

In `auth_pages_test.dart`, replace every signed-in `expect(find.text('Catalog'), findsOneWidget)` with `expect(find.text('trails'), findsOneWidget)`. Leave `find.text('Catalog'), findsNothing` and auth-gate `find.text('Discover'), findsNothing` unchanged.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart test/features/auth/auth_pages_test.dart`
Expected: FAIL — list still shows `Catalog` and dropdowns

- [ ] **Step 3: Restyle `CatalogListPage`**

Keep Cubit wiring, Sign out, Retry, pull-to-refresh, cursor load-more, AuthBloc listener, and failure mapping.

Change chrome:

- `AppBar` with no title
- Body `Column`: padding `20` horizontal; `CatalogHeader(primary: l10n.catalogTitlePrimary, secondary: l10n.catalogTitleSecondary)`; `CatalogFilterChips` bound to the existing `_category` / `_difficulty` state; `Expanded` list
- Replace `_DestinationRow` / `ListTile` with `DestinationCard` that pushes `AppRouter.destination(destination.id)`
- Loading spinner color `inkMuted`
- Empty / error / offline copy stays, color `inkMuted`
- Solid `colors.bg`
- Delete dropdown helpers that the chips replace

Do not change `CatalogListCubit`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart test/features/auth/auth_pages_test.dart`
Expected: PASS. Keep the existing Pinatubo detail test (`Access status` and `unknown`) until Task 6. The new list test must already find `STATUS NOT RECENTLY CHECKED` on the Pinatubo card.

Do not commit unless asked.

---

### Task 6: Restyle destination detail

**Files:**
- Modify: `mobile/lib/features/catalog/presentation/pages/destination_detail_page.dart`
- Modify: `mobile/test/features/catalog/catalog_pages_test.dart`

**Interfaces:**
- Consumes: Task 3 widgets, `catalogDateLabel`, `catalogCategoryLabel`, `catalogDifficultyLabel`; existing `DestinationDetailBloc`
- Produces: restyled detail page. Bloc API unchanged

- [ ] **Step 1: Update detail tests first**

Replace the Pinatubo test with:

```dart
  testWidgets('Pinatubo shows Status not recently checked', (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mount Pinatubo'));
    await tester.pumpAndSettle();
    expect(find.text('Mount Pinatubo'), findsWidgets);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsWidgets);
    expect(find.text('2026-09-01'), findsWidgets);
    expect(find.byType(DestinationBlob), findsOneWidget);
  });
```

Keep Daraitan `unknown` × 3, Pulag registration note, Yes/No, not found, offline, and cache tests.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart`
Expected: FAIL — detail still shows `unknown` for Pinatubo status and has no blob

- [ ] **Step 3: Restyle `DestinationDetailPage`**

Keep Bloc wiring and failure mapping.

Change chrome:

- `AppBar` with back arrow only, no title
- `ListView` padding `20`
- Name in `headlineMedium`
- `DestinationBlob(destinationId: destination.id, width: null, height: 200)` so the blob fills the content width
- `DifficultyChip` and `StatusChip`, then last checked via `catalogDateLabel`
- Mono metadata rows for category, registration, guide, fees, region, elevation
- Missing registration, guide, fees, elevation stay `unknown`
- Known registration/guide stay Yes/No, or the registration note when present
- Elevation stays the shipped number
- Do not add jump-off, duration, province, municipality, source URL, latitude, longitude, Report a closure, points, or Conquered/Visited
- Loading spinner `inkMuted`
- Empty / error / offline / not found copy stays, color `inkMuted`

Do not change `DestinationDetailBloc`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart`
Expected: PASS

Do not commit unless asked.

---

### Task 7: Accessibility checks and full suite

**Files:**
- Modify: `mobile/test/features/catalog/catalog_pages_test.dart`
- Modify: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: restyled list and detail from Tasks 5–6
- Produces: overflow, tap-target, light/dark, and reduced-motion coverage

- [ ] **Step 1: Write the failing or missing checks**

Add to `catalog_pages_test.dart`:

```dart
  testWidgets('catalog list and detail do not overflow at 320x568 and 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Mount Pulag'));
    await tester.pumpAndSettle();
    expect(find.text('PHP 150'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
```

Add to `catalog_widgets_test.dart`:

```dart
  testWidgets('filter chips are at least 48 tall and honor reduced motion',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TaragTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          );
        },
        home: Scaffold(
          body: CatalogFilterChips(
            category: null,
            difficulty: null,
            onCategory: (_) {},
            onDifficulty: (_) {},
          ),
        ),
      ),
    );
    final chip = tester.getSize(
      find.ancestor(of: find.text('Peak'), matching: find.byType(InkWell)).first,
    );
    expect(chip.height, greaterThanOrEqualTo(48));
    expect(chip.width, greaterThanOrEqualTo(48));
    final containers = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(containers, isNotEmpty);
    expect(containers.every((c) => c.duration == Duration.zero), isTrue);
  });

  testWidgets('status chip uses dark statusVerified on open', (tester) async {
    await tester.pumpWidget(_app(const StatusChip(status: 'open'), dark: true));
    final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle_outline));
    expect(icon.color, TaragColors.dark.statusVerified);
  });
```

- [ ] **Step 2: Run the new tests**

Run: `cd mobile && flutter test test/features/catalog/catalog_pages_test.dart test/features/catalog/catalog_widgets_test.dart`
Expected: PASS after any overflow or tap-target fixes in list/detail/chips. If a test fails, fix the layout in the page or widget; do not weaken the assertion.

- [ ] **Step 3: Run the full Flutter suite**

Run: `cd mobile && flutter test`
Expected: all tests PASS

Run: `cd mobile && flutter analyze`
Expected: no issues

No Laravel changes. Do not mark Destination catalog Done. Do not commit unless asked.

- [ ] **Step 4: Verify on a running app if one is connected**

Hot restart, sign in, walk list filters, open Pulag, Daraitan, and Pinatubo. Confirm two-tone `Discover` / `trails`, outlined chips, blob cards, `Status not recently checked` on Pinatubo, Sign out, and offline cache.

If Dart tooling is connected, hot reload or hot restart after the Dart changes.
