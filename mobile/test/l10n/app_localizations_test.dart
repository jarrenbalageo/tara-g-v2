import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/l10n/app_localizations.dart';
import 'package:tarag/main.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  testWidgets('onboarding launch uses localized Discover', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies(database: AppDatabase.memory());
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
  });

  testWidgets('auth strings are localized', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies(database: AppDatabase.memory());
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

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
}
