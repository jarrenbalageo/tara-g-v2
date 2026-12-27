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

  testWidgets(
      'AuthSubmitButton shows a spinner and ignores taps while submitting',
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
