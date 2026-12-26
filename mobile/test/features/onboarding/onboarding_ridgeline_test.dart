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
