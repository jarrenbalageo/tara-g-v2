# Login Design Pass Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the shipped Login screens with the editorial outdoor visual system without changing auth domain behavior.

**Architecture:** Theme-first defaults in `TaragTheme` plus thin auth widgets (`AuthHeader`, `AuthErrorBanner`, upgraded `AuthTextField`). Pages keep their current Bloc wiring, routes, and error mapping. No API, `AuthBloc`, repository, or route changes.

**Tech Stack:** Flutter, material_ui, flutter_bloc, existing `TaragColors` / `TaragTheme`, `app_en.arb`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-27-login-design-pass.md`
- Scope: visual pass on Auth gate, Register, Sign in, Consent, Privacy notice, Forgot password, Reset password, Placeholder home
- Headers: back arrow only; two-tone short headline in the body (`ink` / `inkMuted`)
- Typography: platform sans; type scale centralized in `TaragTheme`
- Background: solid `bg` (`#F4F0ED` / `#12110F`); no contours; no climb scene
- No taglines or helper copy; strings from `mobile/lib/l10n/app_en.arb`
- Motion: `120 ms` error-banner cross-fade; `Duration.zero` when reduced motion is on; no celebrations
- `statusError`: light `#7E3B36`, dark `#E0A09A`
- Do not use `accent` (`#F683F6`) for text or borders
- Zero domain, API, `AuthBloc`, repository, or routing behavior changes
- No Google, Apple, account deletion, logout-all UI, or custom font bundling
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Do not mark Onboarding or Login Status Done
- Every HTTP call stays in try/catch (no HTTP changes in this pass)
- Launch copy is plain English

## File map

Create:

- `mobile/lib/features/auth/presentation/widgets/auth_header.dart`
- `mobile/lib/features/auth/presentation/widgets/auth_error_banner.dart`
- `mobile/lib/features/auth/presentation/widgets/auth_submit_button.dart`
- `mobile/test/features/auth/auth_widgets_test.dart`

Modify:

- `mobile/lib/core/theme/tarag_colors.dart`
- `mobile/lib/core/theme/tarag_theme.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/lib/l10n/app_localizations.dart` (generated)
- `mobile/lib/l10n/app_localizations_en.dart` (generated)
- `mobile/lib/features/auth/presentation/widgets/auth_text_field.dart`
- `mobile/lib/features/auth/presentation/pages/auth_gate_page.dart`
- `mobile/lib/features/auth/presentation/pages/register_page.dart`
- `mobile/lib/features/auth/presentation/pages/sign_in_page.dart`
- `mobile/lib/features/auth/presentation/pages/consent_page.dart`
- `mobile/lib/features/auth/presentation/pages/privacy_notice_page.dart`
- `mobile/lib/features/auth/presentation/pages/forgot_password_page.dart`
- `mobile/lib/features/auth/presentation/pages/reset_password_page.dart`
- `mobile/lib/features/auth/presentation/pages/placeholder_home_page.dart`
- `mobile/test/core/tarag_theme_test.dart`
- `mobile/test/features/auth/auth_pages_test.dart`
- `mobile/test/features/onboarding/onboarding_page_test.dart`

---

### Task 1: Theme tokens and TaragTheme defaults

**Files:**
- Modify: `mobile/lib/core/theme/tarag_colors.dart`
- Modify: `mobile/lib/core/theme/tarag_theme.dart`
- Test: `mobile/test/core/tarag_theme_test.dart`

**Interfaces:**
- Consumes: existing `TaragColors` light/dark tokens
- Produces: `TaragColors.statusError`; `TaragTheme.light()` / `dark()` with type scale, pill buttons, flat AppBar, checkbox theme, `ColorScheme.error`

- [ ] **Step 1: Write the failing tests**

Add to `mobile/test/core/tarag_theme_test.dart`:

```dart
  test('statusError tokens match the login design pass', () {
    expect(TaragColors.light.statusError, const Color(0xFF7E3B36));
    expect(TaragColors.dark.statusError, const Color(0xFFE0A09A));
  });

  test('themes expose the editorial type scale and pill buttons', () {
    final light = TaragTheme.light();
    expect(light.colorScheme.error, TaragColors.light.statusError);
    expect(light.textTheme.displayMedium?.fontSize, 40);
    expect(light.textTheme.displayMedium?.height, 44 / 40);
    expect(light.textTheme.headlineMedium?.fontSize, 28);
    expect(light.textTheme.bodyLarge?.fontSize, 16);
    expect(light.textTheme.labelLarge?.fontSize, 14);
    final filled = light.filledButtonTheme.style!;
    expect(filled.backgroundColor?.resolve({}), TaragColors.light.pill);
    expect(filled.foregroundColor?.resolve({}), TaragColors.light.onPill);
    expect(
      filled.backgroundColor?.resolve({WidgetState.disabled}),
      TaragColors.light.sunken,
    );
    expect(filled.minimumSize?.resolve({}), const Size.fromHeight(48));
    expect(filled.shape?.resolve({}), isA<StadiumBorder>());
    final outlined = light.outlinedButtonTheme.style!;
    expect(outlined.foregroundColor?.resolve({}), TaragColors.light.ink);
    expect(outlined.side?.resolve({})?.color, TaragColors.light.border);
    expect(light.appBarTheme.scrolledUnderElevation, 0);
  });
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/core/tarag_theme_test.dart`
Expected: FAIL — `statusError` is not defined / type scale or button theme missing

- [ ] **Step 3: Add `statusError` and theme defaults**

In `TaragColors`, add `required this.statusError` and:

```dart
  final Color statusError;
```

Light: `statusError: Color(0xFF7E3B36)`  
Dark: `statusError: Color(0xFFE0A09A)`

Replace `TaragTheme._theme` with:

```dart
  static ThemeData _theme(TaragColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.pill,
      onPrimary: colors.onPill,
      secondary: colors.accentInk,
      onSecondary: colors.isDark ? colors.onPill : colors.surface,
      error: colors.statusError,
      onError: colors.isDark ? colors.onPill : colors.surface,
      surface: colors.bg,
      onSurface: colors.ink,
    );
    const labelLarge = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      textTheme: TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          height: 44 / 40,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.4,
          color: colors.ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          height: 34 / 28,
          fontWeight: FontWeight.w500,
          color: colors.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 20,
          height: 26 / 20,
          fontWeight: FontWeight.w500,
          color: colors.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
          color: colors.ink,
        ),
        labelLarge: labelLarge,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.pill,
          foregroundColor: colors.onPill,
          disabledBackgroundColor: colors.sunken,
          disabledForegroundColor: colors.inkMuted,
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          disabledForegroundColor: colors.inkMuted,
          side: BorderSide(color: colors.border),
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.ink,
          disabledForegroundColor: colors.inkMuted,
          minimumSize: const Size(48, 48),
          textStyle: labelLarge,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.pill;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colors.onPill),
        side: BorderSide(color: colors.border, width: 1.5),
      ),
    );
  }
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/core/tarag_theme_test.dart`
Expected: PASS

---

### Task 2: Localization strings

**Files:**
- Modify: `mobile/lib/l10n/app_en.arb`
- Modify (generated): `mobile/lib/l10n/app_localizations.dart`, `mobile/lib/l10n/app_localizations_en.dart`

**Interfaces:**
- Produces: `authGateTitlePrimary`, `authGateTitleSecondary`, `registerTitlePrimary`, `registerTitleSecondary`, `signInTitlePrimary`, `signInTitleSecondary`, `consentTitlePrimary`, `consentTitleSecondary`, `privacyTitlePrimary`, `privacyTitleSecondary`, `forgotTitlePrimary`, `forgotTitleSecondary`, `resetTitlePrimary`, `resetTitleSecondary`, `showPassword`, `hidePassword`

- [ ] **Step 1: Add the arb keys**

Insert before the region keys in `mobile/lib/l10n/app_en.arb`:

```json
  "authGateTitlePrimary": "taraG",
  "authGateTitleSecondary": "Account",
  "registerTitlePrimary": "Create",
  "registerTitleSecondary": "account",
  "signInTitlePrimary": "Sign",
  "signInTitleSecondary": "in",
  "consentTitlePrimary": "Location and",
  "consentTitleSecondary": "summit evidence",
  "privacyTitlePrimary": "Privacy",
  "privacyTitleSecondary": "notice",
  "forgotTitlePrimary": "Forgot",
  "forgotTitleSecondary": "password",
  "resetTitlePrimary": "Reset",
  "resetTitleSecondary": "password",
  "showPassword": "Show password",
  "hidePassword": "Hide password",
```

Keep existing `consentTitle`, `resetSent`, and button labels.

- [ ] **Step 2: Generate localizations**

Run: `cd mobile && flutter gen-l10n`
Expected: generated getters exist for every new key

---

### Task 3: AuthHeader, AuthErrorBanner, AuthTextField, AuthSubmitButton

**Files:**
- Create: `mobile/lib/features/auth/presentation/widgets/auth_header.dart`
- Create: `mobile/lib/features/auth/presentation/widgets/auth_error_banner.dart`
- Create: `mobile/lib/features/auth/presentation/widgets/auth_submit_button.dart`
- Modify: `mobile/lib/features/auth/presentation/widgets/auth_text_field.dart`
- Test: `mobile/test/features/auth/auth_widgets_test.dart`

**Interfaces:**
- Produces:
  - `AuthHeader({required String primary, required String secondary})`
  - `AuthErrorBanner({required String? message})`
  - `AuthSubmitButton({required String label, required VoidCallback? onPressed, required bool submitting})`
  - `AuthTextField` keeps existing props; password toggle tooltips come from l10n

- [ ] **Step 1: Write the failing widget tests**

Create `mobile/test/features/auth/auth_widgets_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_header.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:tarag/l10n/app_localizations.dart';

Widget _app(Widget child, {bool dark = false, bool disableAnimations = false}) {
  return MaterialApp(
    theme: TaragTheme.light(),
    darkTheme: TaragTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, appChild) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
        ),
        child: appChild!,
      );
    },
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('AuthHeader shows two-tone lines and one semantics header',
      (tester) async {
    await tester.pumpWidget(
      _app(const AuthHeader(primary: 'Sign', secondary: 'in')),
    );
    expect(find.text('Sign'), findsOneWidget);
    expect(find.text('in'), findsOneWidget);
    expect(find.bySemanticsLabel('Sign in'), findsOneWidget);
  });

  testWidgets('AuthErrorBanner pairs the icon with statusError text',
      (tester) async {
    await tester.pumpWidget(
      _app(const AuthErrorBanner(message: 'Email or password is incorrect.')),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final text = tester.widget<Text>(
      find.text('Email or password is incorrect.'),
    );
    expect(text.style?.color, TaragColors.light.statusError);
  });

  testWidgets('AuthErrorBanner is instant when reduced motion is on',
      (tester) async {
    await tester.pumpWidget(
      _app(
        const AuthErrorBanner(message: 'No network connection.'),
        disableAnimations: true,
      ),
    );
    final switcher = tester.widget<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );
    expect(switcher.duration, Duration.zero);
  });

  testWidgets('password toggle uses Show password then Hide password',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var obscure = true;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            return AuthTextField(
              controller: controller,
              label: 'Password',
              obscureText: obscure,
              onToggleObscure: () => setState(() => obscure = !obscure),
            );
          },
        ),
      ),
    );
    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('AuthSubmitButton shows a spinner and ignores taps while submitting',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        AuthSubmitButton(
          label: 'Sign in',
          submitting: true,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd mobile && flutter test test/features/auth/auth_widgets_test.dart`
Expected: FAIL — widgets not found / tooltips still missing

- [ ] **Step 3: Implement the widgets**

`auth_header.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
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

`auth_error_banner.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 120),
      child: message == null
          ? const SizedBox.shrink()
          : Semantics(
              liveRegion: true,
              child: Row(
                key: ValueKey(message),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 20, color: colors.statusError),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message!,
                      style: TextStyle(
                        color: colors.statusError,
                        fontSize: 14,
                        height: 20 / 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
```

`auth_submit_button.dart`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.submitting,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return FilledButton(
      onPressed: submitting ? null : onPressed,
      child: submitting
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.inkMuted,
              ),
            )
          : Text(label),
    );
  }
}
```

Upgrade `AuthTextField`:
- Import `app_localizations.dart`
- `labelStyle: TextStyle(color: colors.inkMuted)`
- `floatingLabelStyle` ink, or `statusError` when `errorText != null`
- `errorStyle: TextStyle(color: colors.statusError, fontSize: 12, height: 16 / 12)`
- `errorBorder` / `focusedErrorBorder`: `1.5 px` `statusError`
- `focusedBorder`: `1.5 px` `accentInk`
- `suffixIcon`: if `errorText != null` and `onToggleObscure != null`, `Row(mainAxisSize: MainAxisSize.min)` with `Icon(Icons.error_outline, size: 20, color: colors.statusError)` then the toggle; if only error, the icon; if only toggle, the toggle
- Toggle tooltip: `obscureText ? l10n.showPassword : l10n.hidePassword`
- Keep `InputDecoration.errorText`

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd mobile && flutter test test/features/auth/auth_widgets_test.dart`
Expected: PASS

---

### Task 4: Restyle auth pages and update finders

**Files:**
- Modify: all eight auth pages listed in the file map
- Modify: `mobile/test/features/auth/auth_pages_test.dart`
- Modify: `mobile/test/features/onboarding/onboarding_page_test.dart`

**Interfaces:**
- Consumes: Task 1 theme, Task 2 strings, Task 3 widgets
- Produces: restyled pages; gate `Sign in` is `OutlinedButton`; consent header is split so tests use `find.bySemanticsLabel('Location and summit evidence')`

Shared page rules:
- `backgroundColor: colors.bg`
- Secondary pages: `AppBar()` with no title
- Padding: `20` horizontal
- `12` between fields, `24` before primary action
- Form errors use `AuthErrorBanner`; field errors stay on `AuthTextField.errorText`
- Primary submit uses `AuthSubmitButton`

**AuthGatePage:** no AppBar. `AuthHeader(primary: l10n.authGateTitlePrimary, secondary: l10n.authGateTitleSecondary)` near the top. Bottom: `Register` `FilledButton`, `12` gap, `Sign in` `OutlinedButton`.

**RegisterPage:** `AppBar()`, `AuthHeader` Create / account, existing fields, `AuthSubmitButton` Continue.

**SignInPage:** `AppBar()`, `AuthHeader` Sign / in, fields, `AuthErrorBanner`, `AuthSubmitButton` Sign in, Forgot password `TextButton`. Keep `_submitted` clearing when opening Forgot password.

**ConsentPage:** replace `Column` + `Spacer` with `Expanded` `ListView` (header, surface card radius 16 / hairline containing `consentBody` and Privacy notice, terms checkbox, error banner) and pinned footer (`Agree` `AuthSubmitButton`, `12` gap, `Not now` `OutlinedButton`). Decline stays a no-op that remains on consent.

**PrivacyNoticePage:** `AppBar()`, header Privacy / notice, surface card with `consentBody`.

**ForgotPasswordPage / ResetPasswordPage:** headers Forgot / password and Reset / password; `AuthErrorBanner`; `AuthSubmitButton`. Keep existing success navigation and `_submitted` clearing.

**PlaceholderHomePage:** padding `20`; `Retry` as `OutlinedButton`; `Sign out` as `FilledButton`. Headline stays `l10n.placeholderHome`.

Test updates:
- Add `_openSignIn` that taps `OutlinedButton` labeled `Sign in`
- Replace every gate-open `FilledButton` `Sign in` tap with `_openSignIn`
- Keep submit taps as `FilledButton` `Sign in`
- Gate expects: `FilledButton` Register, `OutlinedButton` Sign in
- Consent presence: `find.bySemanticsLabel('Location and summit evidence')`
- `find.text('Location and summit evidence')` will not match the split headline
- Onboarding tests: gate `Sign in` becomes `OutlinedButton`
- Placeholder Retry, if asserted later, is `OutlinedButton`

- [ ] **Step 1: Update the existing tests first so they describe the new chrome**

In `auth_pages_test.dart`:

```dart
Future<void> _openSignIn(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
  await tester.pumpAndSettle();
}
```

Gate test:

```dart
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
```

Replace consent `find.text('Location and summit evidence')` with `find.bySemanticsLabel('Location and summit evidence')`.

Replace the first Sign-in tap in each flow (opening the form) with `_openSignIn`. Leave the second tap (submitting the form) as `FilledButton`.

In `onboarding_page_test.dart`, change the three gate `Sign in` expects to `OutlinedButton`.

- [ ] **Step 2: Run the updated tests to verify they fail**

Run: `cd mobile && flutter test test/features/auth/auth_pages_test.dart test/features/onboarding/onboarding_page_test.dart`
Expected: FAIL — gate Sign in is still a `FilledButton`; consent still has a single AppBar title string

- [ ] **Step 3: Restyle the eight pages to the spec layouts**

Implement the shared rules and per-screen layouts above. Keep every existing callback, Bloc event, route, and error-mapping branch.

- [ ] **Step 4: Run the page tests to verify they pass**

Run: `cd mobile && flutter test test/features/auth/auth_pages_test.dart test/features/onboarding/onboarding_page_test.dart`
Expected: PASS

---

### Task 5: Design-pass widget coverage and full suite

**Files:**
- Modify: `mobile/test/features/auth/auth_pages_test.dart`

**Interfaces:**
- Consumes: restyled pages from Task 4

- [ ] **Step 1: Add the remaining spec tests**

```dart
  testWidgets('failed sign-in shows error icon and statusError in light and dark',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        return http.Response(
          '{"code":"invalid_credentials","message":"Email or password is incorrect."}',
          401,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final error = tester.widget<Text>(
      find.text('Email or password is incorrect.'),
    );
    expect(error.style?.color, TaragColors.light.statusError);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    final darkError = tester.widget<Text>(
      find.text('Email or password is incorrect.'),
    );
    expect(darkError.style?.color, TaragColors.dark.statusError);
  });

  testWidgets('Register and Consent do not overflow at 320x568 and 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await _openRegister(tester);
    expect(tester.takeException(), isNull);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign in submit shows a spinner while the request is in flight',
      (tester) async {
    final hold = Completer<void>();
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        await hold.future;
        return http.Response(jsonEncode({'data': {'token': 'tok', 'user': _userJson}}), 200);
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
  });
```

Match the existing login success JSON shape used in this file (`token` + `user`). If the live mock uses a different envelope, copy that envelope exactly.

Also add 320×568 / 200% overflow checks for Sign in and Reset password by opening those screens and calling `tester.takeException()`.

- [ ] **Step 2: Run the new tests, then the full Flutter suite**

Run: `cd mobile && flutter test test/features/auth/auth_pages_test.dart`
Expected: PASS

Run: `cd mobile && flutter test`
Expected: all tests PASS

Run: `cd mobile && flutter analyze`
Expected: no issues

- [ ] **Step 3: Verify on a running app if one is connected**

Hot restart, walk Auth gate → Register → Consent → Privacy, Sign in, Forgot password, Reset password. Confirm two-tone headlines, pill buttons, outlined Sign in, error icon, no overflow.

Do not mark Login or Onboarding Done. Do not commit unless asked.
