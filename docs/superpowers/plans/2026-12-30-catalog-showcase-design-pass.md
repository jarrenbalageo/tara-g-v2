# Catalog Showcase Design Pass Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the catalog list and detail screens on `feat/catalog-design-pass` with a single horizontal filter row (difficulty toggle + icon category chips), tall showcase destination cards, and a full-bleed hero detail view with a floating back button and frosted-glass summary card.

**Architecture:** Presentation-only updates within `mobile/lib/core/theme/tarag_colors.dart` and `mobile/lib/features/catalog/presentation/`. Adds two contrast-checked glass tokens (`glassFill`, `glassBorder`) and one thin widget (`CatalogGlassCard`), updates `CatalogFilterChips`, `DestinationCard`, `CatalogListPage`, and `DestinationDetailPage`, with zero changes to Cubit, Bloc, repositories, Drift, routes, l10n keys, or Laravel APIs.

**Tech Stack:** Flutter, `material_ui`, `flutter_bloc`, `flutter_test`, `TaragColors` / `TaragTheme`.

## Global Constraints

- Keep `TaragColors` light (`#F4F0ED`) and dark (`#12110F`) with `ThemeMode.system`.
- `glassFill`: light `Color(0xE6F4F0ED)`, dark `Color(0xD91C1B19)`; `glassBorder`: light `Color(0x99FFFFFF)`, dark `Color(0x24FFFFFF)`.
- Never use `accent` (`#F683F6`) for text or borders; use only as a `6 × 6` non-text active indicator dot on the difficulty filter button.
- Zero `BackdropFilter` inside scrolling list cards. `CatalogGlassCard` falls back to opaque `colors.surface` + `1 px colors.hairline` when `MediaQuery.disableAnimationsOf(context)` is true.
- Tap targets ≥ `48 × 48`. List and detail must not overflow at `320 × 568` with `TextScaler.linear(2.0)`.
- Zero new arb keys; reuse `l10n.difficulty`, `l10n.back`, and existing strings.

---

### Task 1: Add `glassFill` and `glassBorder` to `TaragColors`

**Files:**
- Modify: `mobile/lib/core/theme/tarag_colors.dart`
- Test: `mobile/test/core/tarag_theme_test.dart`

**Interfaces:**
- Produces: `TaragColors.glassFill` (`Color`), `TaragColors.glassBorder` (`Color`) on both `TaragColors.light` and `TaragColors.dark`.

- [ ] **Step 1: Add failing test for `glassFill` and `glassBorder`** in `mobile/test/core/tarag_theme_test.dart`.
- [ ] **Step 2: Run `flutter test test/core/tarag_theme_test.dart`** and verify it fails (missing getters).
- [ ] **Step 3: Add `glassFill` and `glassBorder` fields** to `TaragColors`, `TaragColors.light`, and `TaragColors.dark`.
- [ ] **Step 4: Run `flutter test test/core/tarag_theme_test.dart`** and verify PASS.

---

### Task 2: Create `CatalogGlassCard`

**Files:**
- Create: `mobile/lib/features/catalog/presentation/widgets/catalog_glass_card.dart`
- Test: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: `TaragColors.glassFill`, `TaragColors.glassBorder`, `TaragColors.surface`, `TaragColors.hairline`.
- Produces: `class CatalogGlassCard extends StatelessWidget { const CatalogGlassCard({super.key, required this.child}); }`

- [ ] **Step 1: Add failing widget tests** in `mobile/test/features/catalog/catalog_widgets_test.dart` verifying `BackdropFilter` with `glassFill` by default and opaque `surface` without `BackdropFilter` when `disableAnimations: true`.
- [ ] **Step 2: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify FAIL.
- [ ] **Step 3: Implement `CatalogGlassCard`** using `ClipRRect(borderRadius: BorderRadius.circular(24))`, `BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20))`, and reduced-motion opaque fallback.
- [ ] **Step 4: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify PASS.

---

### Task 3: Single Horizontal Filter Row (`CatalogFilterChips`)

**Files:**
- Modify: `mobile/lib/features/catalog/presentation/widgets/catalog_filter_chips.dart`
- Test: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: `TaragColors`, `AppLocalizations`, `catalogCategoryLabel`, `catalogDifficultyLabel`.
- Produces: unchanged `CatalogFilterChips(category, difficulty, onCategory, onDifficulty)` widget signature, now rendered as one horizontal row with a leading `48 × 48` difficulty filter button (opening a `showModalBottomSheet` for `All / Minor / Major / Technical`) + scrollable icon category chips.

- [ ] **Step 1: Update widget tests** in `mobile/test/features/catalog/catalog_widgets_test.dart` for single `All` chip, category selection with icons, tapping the difficulty toggle button to open the difficulty bottom sheet and pick `Technical` / `All`, active `accent` dot indicator, `48 × 48` tap targets, and reduced motion.
- [ ] **Step 2: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify FAIL.
- [ ] **Step 3: Rewrite `CatalogFilterChips`** with leading `48 × 48` rounded-square (`14` radius) `pill` button (`Icons.tune`, optional `6 × 6` `accent` dot when `difficulty != null`, Semantics label announcing active difficulty), modal bottom sheet for difficulty options, and `Expanded` horizontal `SingleChildScrollView` of `14`-radius icon category chips (`120 ms` / `Duration.zero` under reduced motion).
- [ ] **Step 4: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify PASS.

---

### Task 4: Showcase `DestinationCard`

**Files:**
- Modify: `mobile/lib/features/catalog/presentation/widgets/destination_card.dart`
- Test: `mobile/test/features/catalog/catalog_widgets_test.dart`

**Interfaces:**
- Consumes: `DestinationBlob`, `StatusChip`, `DifficultyChip`, `catalogDateLabel`, `catalogMono`, `TaragColors`.
- Produces: unchanged `DestinationCard(destination, onTap)` signature, rendered as a `24`-radius showcase card with top `StatusChip` + `DifficultyChip` `Wrap`, centered `132`-tall full-width `DestinationBlob`, bottom `name` + mono date + `40 × 40` `pill` arrow badge (`Icons.arrow_forward`).

- [ ] **Step 1: Update `DestinationCard` widget test** in `mobile/test/features/catalog/catalog_widgets_test.dart` verifying `24` radius, `132`-tall `DestinationBlob`, top chips, arrow badge, zero `BackdropFilter`, and whole-card tap.
- [ ] **Step 2: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify FAIL.
- [ ] **Step 3: Implement showcase `DestinationCard`**.
- [ ] **Step 4: Run `flutter test test/features/catalog/catalog_widgets_test.dart`** and verify PASS.

---

### Task 5: Update `CatalogListPage` and `DestinationDetailPage`

**Files:**
- Modify: `mobile/lib/features/catalog/presentation/pages/catalog_list_page.dart`
- Modify: `mobile/lib/features/catalog/presentation/pages/destination_detail_page.dart`
- Test: `mobile/test/features/catalog/catalog_pages_test.dart`

**Interfaces:**
- Consumes: `CatalogHeader`, `CatalogFilterChips`, `DestinationCard`, `DestinationBlob`, `CatalogGlassCard`, `DifficultyChip`, `StatusChip`.
- Produces: restyled list (`16 px` card gap) and restyled detail (`260`-tall `DestinationBlob` hero on `bg`, floating `48 × 48` top-left back button with `l10n.back` tooltip + `Icons.arrow_back` in `SafeArea`, `-40 px` overlapping `CatalogGlassCard`, `24`-radius `surface` metadata card with `hairline` dividers).

- [ ] **Step 1: Update `CatalogListPage` spacing** (`16 px` card gap).
- [ ] **Step 2: Implement restyled `DestinationDetailPage`** with floating back button across all states, hero + overlapping `CatalogGlassCard`, offline/error banner, and grouped metadata card.
- [ ] **Step 3: Update and add tests in `mobile/test/features/catalog/catalog_pages_test.dart`** (difficulty bottom sheet filter reload, showcase list scroll for off-screen cards, detail `CatalogGlassCard`, floating back button navigation, `320 × 568` at `2.0x` text scale overflow check).
- [ ] **Step 4: Run full `flutter test` and `flutter analyze`** in `mobile/`.
