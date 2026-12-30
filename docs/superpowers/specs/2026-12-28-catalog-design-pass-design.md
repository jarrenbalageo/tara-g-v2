# Catalog Design Pass

Date: 2026-12-28 (Updated: 2026-12-30)  
Status: approved  
Sources:
- [Destination catalog domain spec](2026-12-27-destination-catalog-design.md)
- [Login design pass](2026-12-27-login-design-pass.md)
- Notion: [Destination catalog](https://app.notion.com/p/4410f6163d5581379c8ec5eeeee6a6a2)
- Design skill: `.cursor/skills/summit-tracker-gamified-design/SKILL.md`

## Goal

Apply the editorial outdoor visual system (`TaragColors`, light and dark) with
showcase-style card and detail geometry to the shipped catalog list and detail
screens. Domain behavior stays unchanged: sign-in gate, category and difficulty
filters, cursor pagination, cache-then-refresh, Sign out, Retry when onboarding
sync is pending, and offline reads after first load.

This pass restyles:

- List: two-tone headline, single horizontal filter row (difficulty filter
  button + icon category chips), tall showcase destination cards
- Cards: top corner status and difficulty chips, centered blob/contour
  visual, bottom name + last-checked date + high-contrast arrow badge
- Detail: full-bleed blob hero with floating back button, overlapping
  frosted-glass summary card, grouped metadata card (category, registration,
  guide, fees, region, elevation)
- States: loading, empty, error, offline, not found

Zero domain, API, Cubit, Bloc, repository, Drift, or routing behavior changes.

## Decisions

| Topic | Choice |
| --- | --- |
| Palette & theme | Keep `TaragColors` light (`#F4F0ED`) and dark (`#12110F`) with `ThemeMode.system`; add §3.1/§3.6 `glassFill` and `glassBorder` tokens |
| Scope | Presentation-only restyle of shipped list and detail. Skip non-shipped chrome from reference (search bar, favorites, bottom nav, Buy Now CTA) |
| Filter bar | Single horizontal row: leading `48 × 48` difficulty filter button opening a bottom sheet, followed by scrollable icon category chips |
| List cards | Tall `24`-radius showcase cards (`surface` fill, `1 px` `hairline`, no blur): top status + difficulty chips, centered `132`-tall blob visual, bottom title/last-checked + `40 × 40` `pill` arrow badge |
| Detail layout | `260`-tall hero blob + floating `48 × 48` back button + overlapping `24`-radius frosted-glass summary card (`CatalogGlassCard`) + `24`-radius `surface` metadata card |
| Unknown status | Chip says `Status not recently checked` |
| Background | Solid `bg` only, matching login. No contour wallpaper |
| Photos | None yet. Deterministic 6-path `sunken` blob plus nested `contour` curves |
| Copy | All strings from `mobile/lib/l10n/app_en.arb`. No taglines or helper text |
| Motion | `120 ms` chip/toggle transition; instant and opaque-glass fallback when reduced motion is enabled |

## Architecture

Presentation only. `CatalogListCubit`, `DestinationDetailBloc`, repositories,
Drift cache, and Laravel APIs stay unchanged. Routing stays the same.

`TaragColors` already has `statusVerified`, `statusNeutral`, and `statusError`,
and gains `glassFill` and `glassBorder` (per skill §3.1 and §3.6). Difficulty
chips stay neutral: `sunken` fill, `ink` label, 1 / 2 / 3 peak glyph. Status
always pairs color with an icon and a label.

Catalog widgets live under `mobile/lib/features/catalog/presentation/widgets/`:

- `CatalogHeader` — two-tone headline
- `CatalogFilterChips` — single horizontal row (leading difficulty toggle +
  bottom sheet, scrollable category icon chips)
- `DestinationCard` — tall showcase card with top chips, centered blob, bottom
  title/last-checked and arrow badge
- `DestinationBlob` — deterministic 6-path `sunken` blob plus nested `contour`
  curves
- `CatalogGlassCard` — frosted-glass summary container (`BackdropFilter` blur
  with §3.6 contrast-safe alpha and reduced-motion opaque fallback)
- `DifficultyChip` and `StatusChip`

List and detail pages compose those widgets. Cubit and Bloc still own loading,
filters, pagination, and errors. Widgets never call repositories or HTTP.

Do not import auth widgets into catalog. `CatalogHeader` stays in catalog's own
file.

## Visual System & Theme (`mobile/lib/core/theme/`)

### `TaragColors`

Keep all existing tokens and add:

- `glassFill`: light `Color(0xE6F4F0ED)` (`#F4F0ED` @ 90%), dark
  `Color(0xD91C1B19)` (`#1C1B19` @ 85%)
- `glassBorder`: light `Color(0x99FFFFFF)` (`#FFFFFF` @ 60%), dark
  `Color(0x24FFFFFF)` (`#FFFFFF` @ 14%)

Contrast over any backdrop remains ≥ 4.5:1 for `ink` and `inkMuted` (skill §3.3
and §3.6). Never use `accent` (`#F683F6`) for text or borders; use it only as a
small non-text active dot on the difficulty filter button. Unselected category
chips use `border`, not `hairline`, so the control outline meets 3:1.

### Type and chrome

Keep the login type scale and pill button themes. Catalog uses:

- Platform monospace for last-checked dates, chip labels, and detail metadata
  rows. Do not bundle a custom font in this pass
- Mono uppercase is visual only. Arb strings stay sentence case
- Screen edge padding `20 px`. Card padding `16 px`. Gap between cards `16 px`
- Showcase cards, glass summary card, and metadata card: `24` radius, no shadow
- Filter button and category chips: `14` radius

## Widgets

### `CatalogHeader`

Same contract as `AuthHeader`: `primary` and `secondary`, `displayMedium`,
line 1 `ink` w500, line 2 `inkMuted` w400. Semantics header announces
`'$primary $secondary'` once. Wraps at 200% text without clipping.

### `CatalogFilterChips`

Single horizontal row:

1. **Leading difficulty filter button** (pinned at the start of the row, before
   the scrolling category chips): `48 × 48` rounded-square (`14` radius) button,
   `pill` fill with `onPill` `Icons.tune`. When `difficulty != null`, shows a
   `6 × 6` `accent` dot in the top-right corner of the button and announces the
   active selection in Semantics (`'Difficulty: <label>'`; otherwise
   `'Difficulty'`). Tapping opens a `showModalBottomSheet` (`surface` fill,
   `24` top radius) titled with `l10n.difficulty` and four `48`-tall options:
   All, Minor, Major, Technical (with 1 / 2 / 3 `Icons.terrain` glyphs; active
   option styled in `pill` fill + `onPill` text). Selecting an option calls
   `onDifficulty(value)` and pops the sheet.
2. **Scrollable category chips** (`Expanded` + horizontal
   `SingleChildScrollView`, `8 px` gap): All (`Icons.apps`), Peak
   (`Icons.terrain`), Trail (`Icons.route`), Camp (`Icons.cabin`), Viewpoint
   (`Icons.landscape`), Waterfall (`Icons.water`), Landmark (`Icons.place`).
   Each chip is at least `48` tall, `14` radius, `12 px` horizontal padding.
   Unselected: `surface` fill, `1 px` `border`, `ink` icon and label. Selected:
   `pill` fill, `onPill` icon and label. Selected state is exposed to screen
   readers.

Chip transitions use `120 ms`; instant when
`MediaQuery.disableAnimationsOf(context)` is true.

### `DestinationBlob`

Fixed set of six organic blob paths drawn in code (`destination.id.hashCode.abs() % 6`)
so list and detail render the same shape for a given destination. Fill `sunken`
with three nested `contour` curves. No animation. Excluded from semantics.

- List showcase card centerpiece: full inner card width, `132` tall
- Detail hero visual: full screen width, `260` tall

### `DifficultyChip`

`sunken` fill, `ink` mono label, plus `Icons.terrain` repeated 1 / 2 / 3 times
for minor / major / technical.

### `StatusChip`

`surface` fill, `1 px` `hairline`, status-color icon and mono label.

| Public status | Color | Icon | Label |
| --- | --- | --- | --- |
| `open` | `statusVerified` | `Icons.check_circle_outline` | `Open` |
| `closed` | `statusError` | `Icons.cancel_outlined` | `Closed` |
| `unknown`, missing, or stale | `statusNeutral` | `Icons.help_outline` | `Status not recently checked` |

### `DestinationCard`

Whole card is a single `InkWell` tap target opening `/destinations/{id}`.
Container: `surface` fill, `24` radius, `1 px` `hairline` border, `16 px`
padding, zero `BackdropFilter` blur (keeps list scrolling smooth on budget
Android devices).

Vertical stack inside the card:

1. **Top bar**: `SizedBox(width: double.infinity)` containing a `Wrap` with
   `alignment: WrapAlignment.spaceBetween`, `spacing: 8`, `runSpacing: 8` for
   `StatusChip` (left) and `DifficultyChip` (right), wrapping cleanly at 200%
   text scale.
2. **Centerpiece**: `12 px` vertical margin around `DestinationBlob(height: 132, width: double.infinity)`.
3. **Bottom bar**: `Row` (`crossAxisAlignment: CrossAxisAlignment.end`) with:
   - Left (`Expanded`): `destination.name` (`titleMedium`, `ink`) + `4 px` gap +
     `catalogDateLabel(l10n, destination.accessStatusCheckedAt)` in mono
     `inkMuted`.
   - Right (`12 px` gap): decorative `40 × 40` rounded-square (`12` radius)
     `pill` container with `onPill` `Icons.arrow_forward` (excluded from
     semantics so the card announces cleanly once).

### `CatalogGlassCard`

Reusable frosted summary card (`24` radius, `16 px` padding) used once on
`DestinationDetailPage` (never inside scrolling list items):

- Normal mode: `ClipRRect(borderRadius: 24)` + `BackdropFilter(ImageFilter.blur(sigmaX: 20, sigmaY: 20))` + `DecoratedBox` with `colors.glassFill` and `1 px` `colors.glassBorder`.
- Reduced motion (`MediaQuery.disableAnimationsOf(context)` is true): skips
  `BackdropFilter` and renders opaque `colors.surface` with `1 px`
  `colors.hairline`.

## Screens (`mobile/lib/features/catalog/presentation/pages/`)

### List (`CatalogListPage`)

Solid `colors.bg`. Flat `AppBar` with no title; Sign out stays in actions, and
Retry appears there only when onboarding sync is pending.

Body has `20 px` horizontal padding:

1. `CatalogHeader` (`Discover` / `trails`)
2. `16 px` gap
3. `CatalogFilterChips` (single horizontal row)
4. `16 px` gap
5. Scrollable list of showcase `DestinationCard` items (`16 px` vertical gap),
   preserving `RefreshIndicator`, cursor load-more pagination, offline/error
   banner, and the `minListHeight` guard so the first card stays tappable at
   `320 × 568` with `TextScaler.linear(2.0)`.

### Detail (`DestinationDetailPage`)

Solid `colors.bg`. No standard `AppBar` on the loaded state; instead, every
state (loaded, loading, error, not found) exposes a floating top-left `48 × 48`
rounded-square (`14` radius) back button inside `SafeArea` (`surface` fill,
`1 px` `hairline`, `ink` `Icons.arrow_back`, semantics label `l10n.back`).

Loaded body (`SingleChildScrollView` with bottom padding `32`):

1. **Hero + overlapping glass card**:
   - Top hero area (`260` tall, full width on `colors.bg` with full-width
     `DestinationBlob(height: 260, width: double.infinity)` so the `sunken`
     organic silhouette and `contour` curves contrast cleanly against `bg`).
   - Floating back button positioned at `SafeArea` top-left (`left: 20, top: 12`).
   - `CatalogGlassCard` overlapping the bottom `40 px` of the hero with `20 px`
     horizontal margin, containing:
     - `Wrap(spacing: 8, runSpacing: 4)` with `DifficultyChip` and `StatusChip`
     - `12 px` gap
     - `destination.name` (`headlineMedium`, `ink`)
     - `6 px` gap
     - Mono `last-checked` date (`YYYY-MM-DD` or `unknown`, `inkMuted`)
2. **Offline / error banner** (when `state.failure != null` or
   `state.fromCache && !state.loading`): `20 px` horizontal padding, `12 px` top
   spacing, `inkMuted` text.
3. **Metadata card** (`20 px` horizontal margin, `16 px` top spacing, `24`
   radius, `surface` fill, `1 px` `hairline`, `16 px` padding):
   Mono metadata rows separated by `1 px` `hairline` dividers:
   - Category (`catalogCategoryLabel`)
   - Registration (`Yes` / `No` / registration note / `unknown`)
   - Guide (`Yes` / `No` / `unknown`)
   - Fees (`feesText` / `unknown`)
   - Region (`destination.region`)
   - Elevation (`elevationM` / `unknown`, no invented unit string)

Do not add jump-off, duration, province, municipality, source URL, latitude, or
longitude. Do not show Report a closure, points, favorites, or Conquered /
Visited.

### States

- Loading: `CircularProgressIndicator(color: colors.inkMuted)`
- Empty: `No destinations` (`inkMuted`)
- Error and offline: existing mapped copy (`inkMuted`)
- Not found: `Destination not found.` (`inkMuted`)

Keep cached rows or cached detail visible when a later refresh fails.

## Localization (`mobile/lib/l10n/app_en.arb`)

No new arb keys are required for this update:

- Existing keys cover every visible and semantic string (`catalogTitlePrimary`,
  `catalogTitleSecondary`, `difficulty`, `allCategories`, `allDifficulties`,
  `statusOpen`, `statusClosed`, `statusNotRecentlyChecked`, `back`, `unknownValue`,
  `yesValue`, `noValue`, categories, difficulties, errors, Sign out, Retry).
- Signed-in catalog proof in tests remains `trails`.

## Errors

Error handling stays as shipped:

| Case | Client |
| --- | --- |
| Empty list or empty filter | Empty state. No fake destinations |
| Destination missing or not public | Detail shows not found |
| Offline / timeout, cache present | Show cached list or detail |
| Offline / timeout, no cache | Typed offline or timeout |
| Server error | Typed server error. Keep any cached rows |
| Sign out | Clears the session and opens the auth gate |

## Accessibility & Verification

- Contrast: only checked `TaragColors` token pairs in light and dark, including
  §3.6 `glassFill` alpha. Status colors always paired with icon and label.
  `accent` used only as non-text active indicator dot on the difficulty toggle.
- Tap targets: difficulty toggle, category chips, difficulty sheet options,
  cards, floating back button, Sign out, and Retry all at least `48 × 48`.
- Overflow check: list and detail render without overflow at `320 × 568` with
  `TextScaler.linear(2.0)`.
- Light and dark theme tests for `TaragColors` (`glassFill`, `glassBorder`) and
  catalog widgets.
- Reduced motion: chip transitions instant and `CatalogGlassCard` renders opaque
  `surface` without `BackdropFilter` when `disableAnimations: true`.

Widget tests in `mobile/test/features/catalog/catalog_pages_test.dart` and
`mobile/test/features/catalog/catalog_widgets_test.dart` update to verify:

- Single horizontal filter row: tapping category chip sets category; tapping the
  difficulty filter button opens the difficulty sheet and selecting an option
  updates the difficulty filter and shows the active indicator
- Showcase `DestinationCard`: renders top chips, `DestinationBlob`, title,
  last-checked date, and opens detail on tap
- Detail screen: floating back button pops route, `CatalogGlassCard` renders
  with `BackdropFilter` by default and opaque fallback when reduced motion is
  enabled, metadata card displays category/registration/guide/fees/region/elevation
- Existing Sign out, Retry, Pinatubo `Status not recently checked`, unknown
  registration/guide/fees, and offline cache tests continue to pass

No Laravel changes. Run `flutter test` and `flutter analyze`. Do not mark
Destination catalog Done in Notion.

## Out of Scope

- Mapbox, nearby map, `bounds`, name search bar
- Real destination photos, organic bento cluster
- Bottom navigation bar, favorites/heart, Buy Now / check-in CTA
- Contour wallpaper behind list or detail
- Report a closure, OSM import, admin, 30–50 launch pack
- Saves, check-ins, points, Conquered / Visited
- Custom font bundling
- Google, Apple, account deletion
- Any Laravel API, migration, Cubit, Bloc, repository, or route changes
- Marking Destination catalog or Login Status Done
