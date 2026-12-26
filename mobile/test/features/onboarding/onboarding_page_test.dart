import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/main.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
  }

  testWidgets('skip opens placeholder auth and asks no permission', (tester) async {
    await pumpApp(tester);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Continue moves to category labels such as peak', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('peak'), findsOneWidget);
    expect(find.text('trail'), findsOneWidget);
    expect(find.text('minor'), findsOneWidget);
  });

  testWidgets('step 3 shows home regions and Skip region', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('NCR'), findsOneWidget);
    expect(find.text('CAR'), findsOneWidget);
    expect(find.text('BARMM'), findsOneWidget);
    expect(find.text('Skip region'), findsOneWidget);
  });

  testWidgets('Continue on step 3 opens placeholder auth', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Back returns to Discover from categories', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
  });

  testWidgets('small screen still shows Discover and Skip', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpApp(tester);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('relaunch restores unfinished step 3', (tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await getIt<SaveOnboardingDraft>()(
      const OnboardingDraft(
        currentStep: 3,
        categories: [],
        difficulties: [],
        completedLocally: false,
      ),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('NCR'), findsOneWidget);
    expect(find.text('Skip region'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });

  testWidgets('restore does not flash step 1 over a saved step 3', (tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await getIt<SaveOnboardingDraft>()(
      const OnboardingDraft(
        currentStep: 3,
        categories: [],
        difficulties: [],
        completedLocally: false,
      ),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pump();
    expect(find.text('Discover'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('NCR'), findsOneWidget);
    expect(find.text('Skip region'), findsOneWidget);
    expect(find.text('Register'), findsNothing);
  });

  testWidgets('restore read failure keeps unfinished step 3 on screen',
      (tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await getIt<SaveOnboardingDraft>()(
      const OnboardingDraft(
        currentStep: 3,
        categories: [],
        difficulties: [],
        completedLocally: false,
      ),
    );
    await getIt.unregister<LoadOnboardingDraft>();
    getIt.registerLazySingleton<LoadOnboardingDraft>(
      () => _FailSecondLoad(getIt<OnboardingRepository>()),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('NCR'), findsOneWidget);
    expect(find.text('Skip region'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    final saved = await getIt<OnboardingRepository>().load();
    expect(saved.currentStep, 4);
    expect(saved.completedLocally, isTrue);
  });

  testWidgets('launch load failure then restore of completed draft opens auth',
      (tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await getIt<SaveOnboardingDraft>()(
      const OnboardingDraft(
        currentStep: 4,
        categories: [],
        difficulties: [],
        completedLocally: true,
      ),
    );
    await getIt.unregister<LoadOnboardingDraft>();
    getIt.registerLazySingleton<LoadOnboardingDraft>(
      () => _FailFirstLoad(getIt<OnboardingRepository>()),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });
}

class _FailFirstLoad extends LoadOnboardingDraft {
  _FailFirstLoad(super.repository);

  var _calls = 0;

  @override
  Future<OnboardingDraft> call() async {
    _calls++;
    if (_calls == 1) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
    }
    return super.call();
  }
}

class _FailSecondLoad extends LoadOnboardingDraft {
  _FailSecondLoad(super.repository);

  var _calls = 0;

  @override
  Future<OnboardingDraft> call() async {
    _calls++;
    if (_calls > 1) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
    }
    return super.call();
  }
}
