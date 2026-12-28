# Catalog Design Pass

Date: 2026-12-28  
Status: approved  
Sources:
- [Destination catalog domain spec](2026-12-27-destination-catalog-design.md)
- [Login design pass](2026-12-27-login-design-pass.md)
- Notion: [Destination catalog](https://app.notion.com/p/4410f6163d5581379c8ec5eeeee6a6a2)
- Design skill: `.cursor/skills/summit-tracker-gamified-design/SKILL.md`

## Goal

Apply the editorial outdoor visual system to the shipped catalog list and
detail after the read path already works. Domain behavior stays the same:
sign-in gate, category and difficulty filters, cursor pages, cache-then-refresh,
Sign out, Retry when sync is pending, and offline after first load.

This pass restyles:

- List: two-tone headline, two rows of outlined filter chips, destination cards
- Cards: blob placeholder, name, difficulty chip, status chip, last-checked date
- Detail: blob header, difficulty and status, registration, guide, fees, region,
  elevation
- States: loading, empty, error, offline, not found

Zero domain, API, Cubit, Bloc, repository, Drift, or routing behavior changes.

## Decisions

| Topic | Choice |
| --- | --- |
| Scope | Restyle shipped list and detail. Blob placeholders with contour fallbacks. No map, search, real photos, closures, points, or Conquered/Visited |
| Rows | Name, difficulty chip, status chip, last-checked date |
| Unknown status | Chip says `Status not recently checked` |
| Filters | Outlined pill chips in two horizontal rows |
| Background | Solid `bg` only, matching login. No contour wallpaper |
| Architecture | Theme-first defaults in `TaragTheme` plus thin catalog widgets |
| Photos | None yet. `sunken` blob plus contour-line drawing |
| Copy | All strings from `mobile/lib/l10n/app_en.arb`. No taglines |
| Motion | `120 ms` chip press; instant when reduced motion is enabled |

## Architecture

Presentation only. `CatalogListCubit`, `DestinationDetailBloc`, repositories,
Drift cache, and Laravel APIs stay unchanged. Routing stays the same.

`TaragColors` gains `statusVerified` for open and `statusNeutral` for unknown.
`statusError` already exists and is used for closed. Difficulty chips stay
neutral: `sunken` fill, `ink` label, 1 / 2 / 3 peak glyph. Status always pairs
color with an icon and a label.

New catalog widgets live under
`mobile/lib/features/catalog/presentation/widgets/`:

- `CatalogHeader` — two-tone headline
- `CatalogFilterChips` — category row and difficulty row
- `DestinationCard` — blob placeholder, name, chips, last checked
- `DestinationBlob` — `sunken` blob plus contour fallback; no photos yet
- `DifficultyChip` and `StatusChip`

List and detail pages compose those widgets. Cubit and Bloc still own loading,
filters, pagination, and errors. Widgets never call repositories or HTTP.

Do not import auth widgets into catalog. `CatalogHeader` matches `AuthHeader`
in catalog's own file.

## Visual System & Theme (`mobile/lib/core/theme/`)

### `TaragColors`

Add:

- `statusVerified`: light `#3F5E4A`, dark `#9DB8A4`
- `statusNeutral`: light `#5C5B59`, dark `#B5B1AC`

Existing tokens remain unchanged, including `statusError`. Do not use `accent`
(`#F683F6`) for text or borders. Unselected filter chips use `border`, not
`hairline`, so the control outline meets 3:1.

### Type and chrome

Keep the login type scale and pill button themes. Catalog adds:

- Platform monospace for last-checked dates and status / difficulty chip labels.
  Do not bundle a custom font in this pass
- Mono uppercase is visual only. Arb strings stay sentence case
- Screen edge padding `20 px`. Card padding `16 px`. Gap between cards `12 px`
- Cards: `16` radius, `surface` fill, `1 px` `hairline` edge, no shadow

## Widgets

### `CatalogHeader`

Same contract as `AuthHeader`: `primary` and `secondary`, `displayMedium`,
line 1 `ink` w500, line 2 `inkMuted` w400. Semantics header announces
`'$primary $secondary'` once. Wraps at 200% text without clipping.

### `CatalogFilterChips`

Two horizontal scrolling rows. Category row: All, Peak, Trail, Camp, Viewpoint,
Waterfall, Landmark. Difficulty row: All, Minor, Major, Technical.

Unselected: transparent fill, `1 px` `border`, `ink` label, pill radius.
Selected: `pill` fill, `onPill` label. Each chip is at least `48 × 48`.
Selecting a value sets that filter. All clears it. Selected state is exposed
to screen readers.

Chip press uses `120 ms`. When `MediaQuery.disableAnimationsOf(context)` is
true, the change is instant.

### `DestinationBlob`

Fixed set of six organic blob paths, drawn in code. No new package and no SVG
asset in this pass. Path index is `destination.id.hashCode.abs() % 6`, so list
and detail use the same shape for the same destination.

Fill `sunken`. Draw three nested contour curves in `contour`. Do not animate
the blob. Exclude the blob from semantics; the card or detail name already
labels the destination.

List thumbnail is `72 × 72`. Detail header blob is `200` tall and full content
width.

### `DifficultyChip`

`sunken` fill, `ink` mono label, plus `Icons.terrain` repeated 1 / 2 / 3 times
for minor / major / technical.

### `StatusChip`

`surface` fill, `1 px` `hairline`, status-colour icon and mono label.

| Public status | Colour | Icon | Label |
| --- | --- | --- | --- |
| `open` | `statusVerified` | `Icons.check_circle_outline` | `Open` |
| `closed` | `statusError` | `Icons.cancel_outlined` | `Closed` |
| `unknown`, missing, or stale | `statusNeutral` | `Icons.help_outline` | `Status not recently checked` |

### `DestinationCard`

Whole card is the tap target, at least `48` tall. Left: `DestinationBlob`.
Right: name in `titleMedium`, difficulty chip, status chip, last-checked in
mono `inkMuted`. Opens `/destinations/{id}`.

## Screens (`mobile/lib/features/catalog/presentation/pages/`)

Solid `colors.bg`. List AppBar has no title. Sign out stays in the app bar.
Retry appears there only when onboarding sync is pending. Detail AppBar is
back arrow only.

### List

Body starts with `CatalogHeader` (`Discover` / `trails`). Then
`CatalogFilterChips`. Then the card list. Pull-to-refresh and cursor load-more
stay as shipped.

Last checked on the card is the `YYYY-MM-DD` date from
`accessStatusCheckedAt`. Missing last checked shows `unknown`. A stale check
still shows its date; the status chip carries `Status not recently checked`.

### Detail

Back arrow. Destination name as a single `headlineMedium` title, not a
two-tone pair. Large `DestinationBlob`. Difficulty chip and status chip, then
last checked in the same `YYYY-MM-DD` format as the list. Missing last checked
shows `unknown`.

Mono metadata rows: category, registration, guide, fees, region, elevation.
Missing registration, guide, fees, elevation, or last checked stay `unknown`.
Known registration and guide stay Yes / No, or the registration note when
present. Elevation stays the shipped number, with no new unit string.

Do not add jump-off, duration, province, municipality, source URL, latitude,
or longitude. Do not show Report a closure, points, or Conquered / Visited.

### States

- Loading: existing spinner, `inkMuted`
- Empty: `No destinations`
- Error and offline: existing mapped copy, `inkMuted`
- Not found: `Destination not found.`

Keep cached rows visible when a later refresh fails. Offline with cache still
shows the cached list or detail.

## Localization (`mobile/lib/l10n/app_en.arb`)

Add:

- `catalogTitlePrimary`: `"Discover"`
- `catalogTitleSecondary`: `"trails"`
- `statusNotRecentlyChecked`: `"Status not recently checked"`
- `statusOpen`: `"Open"`
- `statusClosed`: `"Closed"`

Keep `unknown` for missing registration, guide, fees, elevation, and last
checked. Keep existing category, difficulty, All, Yes, No, empty, not found,
offline, timeout, Sign out, and Retry strings.

`catalogTitle` stays in arb and is unused by these screens. List and detail no
longer show `Catalog`. Signed-in catalog proof in tests is `trails`, because
onboarding already uses `Discover`. Tests that currently look for `Catalog`
switch to `trails`. Tests that assert `Discover` is absent on the auth gate
stay valid.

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

This pass only restyles those states.

## Accessibility & Verification

- Contrast: only checked `TaragColors` token pairs in light and dark. Status
  colours always with icon and label
- Tap targets: chips, cards, Sign out, Retry, and back icon at least `48 × 48`
- List and detail do not overflow at `320 × 568` and `TextScaler.linear(2.0)`
- Light and dark tokens
- Reduced motion: chip press is instant when animations are off

Widget tests in `mobile/test/features/catalog/catalog_pages_test.dart` update
for cards and chips, and add:

- Pinatubo shows `Status not recently checked` instead of status `unknown`
- Filter chips change category and difficulty; dropdown finders go away
- Blob placeholder is present when there is no photo
- Existing Sign out, Retry, unknown registration / guide / fees, and offline
  cache tests still pass

Auth tests that look for `Catalog` update to `trails`. Cubit, Bloc, and
repository tests stay unchanged unless a finder must change.

No Laravel changes. Run `flutter test` and `flutter analyze`. Do not mark
Destination catalog Done in Notion.

## Out of Scope

- Mapbox, nearby map, `bounds`, name search
- Real destination photos, glass stat cards, organic bento cluster
- Contour wallpaper behind list or detail
- Report a closure, OSM import, admin, 30–50 launch pack
- Saves, check-ins, points, Conquered / Visited
- Custom font bundling
- Google, Apple, account deletion
- Any Laravel API, migration, Cubit, Bloc, repository, or route changes
- Marking Destination catalog or Login Status Done
