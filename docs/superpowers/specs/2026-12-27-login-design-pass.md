# Login Design Pass

Date: 2026-12-27  
Status: approved  
Sources:
- [Login and registration domain spec](2026-12-26-login-registration-design.md)
- [Password reset and logout-all spec](2026-12-27-password-reset-logout-all-design.md)
- Notion: [Login and registration](https://app.notion.com/p/4410f6163d5581138458d53c3e034ad4)
- Design skill: `.cursor/skills/summit-tracker-gamified-design/SKILL.md`

## Goal

Apply the editorial outdoor visual system to the shipped Login and registration
screens after the email/password and password-reset domain flows already work.
Keep all auth screens plain and trustworthy: solid `bg`, two-tone grotesk
headlines, outlined inputs, dark pill primary buttons, outlined pill secondary
buttons, and icon-paired error states.

Zero domain, API, `AuthBloc`, repository, or routing behavior changes.

## Decisions

| Topic | Choice |
| --- | --- |
| Headers | Back arrow only at top; two-tone short headline in body (`ink` / `inkMuted`) |
| Typography | Platform sans font; centralized editorial type scale in `TaragTheme` |
| Background | Pure solid `bg` (`#F4F0ED` light / `#12110F` dark), no contours, no climb scene |
| Architecture | Theme-first defaults in `TaragTheme` + thin auth widgets (`AuthHeader`, `AuthErrorBanner`, upgraded `AuthTextField`) |
| Taglines / helper copy | None; every string stays minimal and comes from `mobile/lib/l10n/app_en.arb` |
| Motion | `120 ms` (`motion-fast`) cross-fade on error banners; instant when reduced motion is enabled; no celebrations |

## Visual System & Theme (`mobile/lib/core/theme/`)

### `TaragColors`

Add `statusError`:
- Light: `#7E3B36` (7.85:1 on `surface`, passes AA on `bg`)
- Dark: `#E0A09A` (7.92:1 on `surface`, passes AA on `bg`)

Existing tokens remain unchanged (`bg`, `surface`, `sunken`, `ink`, `inkMuted`,
`pill`, `onPill`, `accent`, `accentInk`, `contour`, `hairline`, `border`).
Do not use `accent` (`#F683F6`) for text or borders.

### `TaragTheme`

Define shared defaults once for both light and dark themes:

- **Typography (`textTheme`)** using platform sans:
  - `displayMedium`: `40 / 44`, `FontWeight.w500`, `letterSpacing: -0.4`, `color: colors.ink`
  - `headlineMedium`: `28 / 34`, `FontWeight.w500`, `color: colors.ink`
  - `titleMedium`: `20 / 26`, `FontWeight.w500`, `color: colors.ink`
  - `bodyLarge`: `16 / 24`, `FontWeight.w400`, `color: colors.ink`
  - `labelLarge`: `14 / 20`, `FontWeight.w500`
- **Buttons**:
  - `FilledButtonThemeData`: `backgroundColor: colors.pill`, `foregroundColor: colors.onPill`, `disabledBackgroundColor: colors.sunken`, `disabledForegroundColor: colors.inkMuted`, `StadiumBorder()`, `minimumSize: Size.fromHeight(48)`, `textStyle: labelLarge`, elevation `0`.
  - `OutlinedButtonThemeData`: transparent fill, `foregroundColor: colors.ink`, `disabledForegroundColor: colors.inkMuted`, `side: BorderSide(color: colors.border)`, `StadiumBorder()`, `minimumSize: Size.fromHeight(48)`, `textStyle: labelLarge`.
  - `TextButtonThemeData`: `foregroundColor: colors.ink`, `disabledForegroundColor: colors.inkMuted`, `minimumSize: Size(48, 48)`, `textStyle: labelLarge`.
- **Chrome & controls**:
  - `AppBarTheme`: `backgroundColor: colors.bg`, `foregroundColor: colors.ink`, `elevation: 0`, `scrolledUnderElevation: 0`.
  - `CheckboxThemeData`: checked fill `colors.pill`, checkmark `colors.onPill`, unchecked side `BorderSide(color: colors.border, width: 1.5)`.
- **ColorScheme**: `error: colors.statusError`.

## Shared Auth Widgets (`mobile/lib/features/auth/presentation/widgets/`)

### `AuthHeader`

- Props: `primary` (`String`), `secondary` (`String`).
- Renders two stacked lines using `displayMedium`:
  - Line 1: `primary` in `colors.ink`, `FontWeight.w500`.
  - Line 2: `secondary` in `colors.inkMuted`, `FontWeight.w400`.
- Wrapped in `Semantics(header: true, label: '$primary $secondary', excludeSemantics: true)` so screen readers announce the full title once without breaking mid-phrase.
- Wraps naturally at 200% text scale without clipping.

### `AuthErrorBanner`

- Props: `message` (`String?`).
- When `message != null`, renders a `Row` with `Icons.error_outline` (`20 px`, `colors.statusError`) + `8 px` gap + `Expanded` `Text` (`14 / 20`, `colors.statusError`).
- Wrapped in `Semantics(liveRegion: true)`.
- Uses `AnimatedSwitcher` with `Duration(milliseconds: 120)` when animations are enabled and `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is true.

### `AuthTextField` (upgraded in place)

- `filled: true`, `fillColor: colors.surface`, `8 px` border radius.
- `enabledBorder`: `1 px` `colors.border`.
- `focusedBorder`: `1.5 px` `colors.accentInk`.
- `errorBorder` / `focusedErrorBorder`: `1.5 px` `colors.statusError`.
- `labelStyle`: `colors.inkMuted`; `floatingLabelStyle`: `colors.ink` (or `colors.statusError` on error).
- Keeps `InputDecoration.errorText` (styled in `colors.statusError`, `12 / 16`) so native field error semantics and `InputDecorator` contracts remain intact, paired with `Icons.error_outline` (`20 px`, `colors.statusError`) in `suffixIcon` when `errorText != null` (placed beside the obscure toggle inside a `Row(mainAxisSize: MainAxisSize.min)` when both are present).
- Password obscure toggle uses a `48 × 48` `IconButton` with localized tooltips (`l10n.showPassword` / `l10n.hidePassword`).

### Primary Submit Indicator

- When `submitting == true`, disable inputs and actions; show an `18 × 18` `CircularProgressIndicator(strokeWidth: 2, color: colors.inkMuted)` centered inside the active disabled `FilledButton` (`sunken` fill, 5.46:1 light / 9.22:1 dark) while preserving the `48 px` button height.

## Screens (`mobile/lib/features/auth/presentation/pages/`)

All auth screens use solid `colors.bg`, `20 px` horizontal padding, `12 px` vertical spacing between form inputs, and `24 px` before primary actions. All secondary pages use `AppBar()` with no `title` (back arrow only).

| Screen | Headline (`ink` / `inkMuted`) | Layout & actions |
| --- | --- | --- |
| `AuthGatePage` | `taraG` / `Account` | No AppBar. Headline pinned near top with generous whitespace; bottom actions: `Register` (`FilledButton`), `12 px` gap, `Sign in` (`OutlinedButton`). |
| `RegisterPage` | `Create` / `account` | Back arrow only. Scrollable `ListView`: `AuthHeader`, Display name, Email, Password, Confirm password, `Continue` (`FilledButton`). |
| `SignInPage` | `Sign` / `in` | Back arrow only. Scrollable `ListView`: `AuthHeader`, Email, Password, `AuthErrorBanner`, `Sign in` (`FilledButton`), `Forgot password` (`TextButton`). |
| `ConsentPage` | `Location and` / `summit evidence` | Back arrow only. `Expanded` scrollable body (`AuthHeader`, `surface` card with `16 px` radius / `1 px` `hairline` stroke containing `l10n.consentBody` and `Privacy notice` `TextButton`, `I accept the terms` checkbox row, `AuthErrorBanner`) above pinned bottom actions (`Agree` `FilledButton`, `12 px` gap, `Not now` `OutlinedButton`). No pressure styling. |
| `PrivacyNoticePage` | `Privacy` / `notice` | Back arrow only. Scrollable `ListView`: `AuthHeader`, `surface` card containing `l10n.consentBody`. |
| `ForgotPasswordPage` | `Forgot` / `password` | Back arrow only. Scrollable `ListView`: `AuthHeader`, Email, `l10n.resetSent` (`inkMuted`) when sent, `AuthErrorBanner`, `Send` (`FilledButton`). |
| `ResetPasswordPage` | `Reset` / `password` | Back arrow only. Scrollable `ListView`: `AuthHeader`, `l10n.resetSent` (`inkMuted`), Email, Token, Password, Confirm password, `AuthErrorBanner`, `Reset password` (`FilledButton`). |
| `PlaceholderHomePage` | Unchanged (`l10n.placeholderHome`) | Inherits `TaragTheme` pill buttons (`Retry` as `OutlinedButton`, `Sign out` as `FilledButton`) with `20 px` padding. Replaced when Destination catalog lands. |

## Localization (`mobile/lib/l10n/app_en.arb`)

Add screen headline pairs so a future Taglish translation can reorder words per screen without breaking layout, plus password visibility tooltips:

- `authGateTitlePrimary`: `"taraG"`
- `authGateTitleSecondary`: `"Account"`
- `registerTitlePrimary`: `"Create"`
- `registerTitleSecondary`: `"account"`
- `signInTitlePrimary`: `"Sign"`
- `signInTitleSecondary`: `"in"`
- `consentTitlePrimary`: `"Location and"`
- `consentTitleSecondary`: `"summit evidence"`
- `privacyTitlePrimary`: `"Privacy"`
- `privacyTitleSecondary`: `"notice"`
- `forgotTitlePrimary`: `"Forgot"`
- `forgotTitleSecondary`: `"password"`
- `resetTitlePrimary`: `"Reset"`
- `resetTitleSecondary`: `"password"`
- `showPassword`: `"Show password"`
- `hidePassword`: `"Hide password"`

Existing strings (`consentTitle`, `resetSent`, error strings, button labels) remain unchanged.

## Accessibility & Verification

- **Contrast**: Only checked `TaragColors` token pairs in both light and dark modes (text ≥ 4.5:1, control borders & focus ≥ 3:1).
- **Tap targets**: Every button, checkbox row, back icon, and visibility toggle ≥ `48 × 48`.
- **Text scaling & small screens**: `ConsentPage`, `RegisterPage`, `SignInPage`, and `ResetPasswordPage` render without overflow at `320 × 568` and `TextScaler.linear(2.0)`.
- **Reduced motion**: `AuthErrorBanner` switches with `Duration.zero` when `disableAnimations` is true.
- **Tests (`mobile/test/features/auth/auth_pages_test.dart`)**:
  - Update `AuthGatePage` `Sign in` finders from `FilledButton` to `OutlinedButton` and update `ConsentPage` header assertions to match `Semantics` / split headline cleanly.
  - Add widget tests for:
    - Light and dark mode token rendering (`bg`, `pill`, `border`, `statusError` + `Icons.error_outline` on failed sign-in).
    - `320 × 568` viewport with `TextScaler.linear(2.0)` on `ConsentPage` and `RegisterPage` (no `FlutterError` overflow).
    - Password toggle tooltips (`Show password` / `Hide password`).
    - Submitting state disables actions and displays `CircularProgressIndicator`.
- Run `flutter test` across the full mobile suite and `dart analyze` (or `flutter analyze`).

## Out of Scope

- Google sign-in, Sign in with Apple, account deletion, and web deletion link (queued future todos).
- Logout-all button (waits for settings screen).
- Any Laravel API, migration, `AuthBloc`, repository, or route changes.
- Custom font asset bundling (deferred; `TaragTheme` type scale makes a later font swap a one-line change).
- Refactoring Onboarding to a `ThemeExtension`.
- Marking Login or Onboarding `Done` in Notion.
