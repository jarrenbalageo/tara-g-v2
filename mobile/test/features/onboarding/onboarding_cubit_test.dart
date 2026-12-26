import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';

void main() {
  late AppDatabase db;
  late OnboardingCubit cubit;
  late OnboardingRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = OnboardingRepositoryImpl(OnboardingLocalDataSource(db));
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('restore starts at step 1', () async {
    await cubit.restore();
    expect(cubit.state.draft.currentStep, 1);
  });

  test('next advances and persists the step', () async {
    await cubit.restore();
    await cubit.next();
    expect(cubit.state.draft.currentStep, 2);
    expect((await repo.load()).currentStep, 2);
  });

  test('skip completes without inventing preferences', () async {
    await cubit.restore();
    await cubit.skip();
    final draft = await repo.load();
    expect(draft.completedLocally, isTrue);
    expect(draft.categories, isEmpty);
    expect(draft.difficulties, isEmpty);
    expect(draft.homeRegion, isNull);
    expect(cubit.state.handedOff, isTrue);
  });

  test('restore returns unfinished step', () async {
    await cubit.restore();
    await cubit.next();
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
    await cubit.restore();
    expect(cubit.state.draft.currentStep, 2);
  });

  test('next on step 3 completes and hands off', () async {
    await cubit.restore();
    await cubit.next();
    await cubit.next();
    await cubit.next();
    expect(cubit.state.draft.currentStep, 4);
    expect(cubit.state.draft.completedLocally, isTrue);
    expect(cubit.state.handedOff, isTrue);
    final draft = await repo.load();
    expect(draft.currentStep, 4);
    expect(draft.completedLocally, isTrue);
  });

  test('next on step 4 completes and hands off', () async {
    await cubit.restore();
    await cubit.next();
    await cubit.next();
    await cubit.next();
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
    await cubit.restore();
    await cubit.next();
    expect(cubit.state.draft.currentStep, 4);
    expect(cubit.state.draft.completedLocally, isTrue);
    expect(cubit.state.handedOff, isTrue);
  });

  test('back decrements to min 1 and persists', () async {
    await cubit.restore();
    await cubit.next();
    await cubit.back();
    expect(cubit.state.draft.currentStep, 1);
    expect((await repo.load()).currentStep, 1);
    await cubit.back();
    expect(cubit.state.draft.currentStep, 1);
  });

  test('toggleCategory and toggleDifficulty persist selections', () async {
    await cubit.restore();
    await cubit.toggleCategory('peak');
    await cubit.toggleDifficulty('major');
    expect(cubit.state.draft.categories, ['peak']);
    expect(cubit.state.draft.difficulties, ['major']);
    await cubit.toggleCategory('peak');
    await cubit.toggleDifficulty('major');
    expect(cubit.state.draft.categories, isEmpty);
    expect(cubit.state.draft.difficulties, isEmpty);
    final draft = await repo.load();
    expect(draft.categories, isEmpty);
    expect(draft.difficulties, isEmpty);
  });

  test('setHomeRegion and skipRegion persist', () async {
    await cubit.restore();
    await cubit.setHomeRegion('CAR');
    expect(cubit.state.draft.homeRegion, 'CAR');
    expect((await repo.load()).homeRegion, 'CAR');
    await cubit.skipRegion();
    expect(cubit.state.draft.homeRegion, isNull);
    expect((await repo.load()).homeRegion, isNull);
  });

  test('skip keeps existing selections', () async {
    await cubit.restore();
    await cubit.toggleCategory('trail');
    await cubit.setHomeRegion('NCR');
    await cubit.skip();
    final draft = await repo.load();
    expect(draft.completedLocally, isTrue);
    expect(draft.categories, ['trail']);
    expect(draft.homeRegion, 'NCR');
    expect(cubit.state.handedOff, isTrue);
  });

  test('save failure keeps the current step and sets failure', () async {
    await cubit.restore();
    await db.close();
    await cubit.next();
    expect(cubit.state.draft.currentStep, 1);
    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.handedOff, isFalse);
  });

  test('mutations during restore do not persist over the saved draft', () async {
    await repo.save(
      const OnboardingDraft(
        currentStep: 3,
        categories: [],
        difficulties: [],
        completedLocally: false,
      ),
    );
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: _DelayedLoad(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
    final restoring = cubit.restore();
    await cubit.next();
    await cubit.skip();
    await restoring;
    expect(cubit.state.draft.currentStep, 3);
    expect(cubit.state.handedOff, isFalse);
    expect((await repo.load()).currentStep, 3);
    expect((await repo.load()).completedLocally, isFalse);
  });

  test('restore does not clobber a skip that already handed off', () async {
    await cubit.restore();
    await cubit.skip();
    expect(cubit.state.handedOff, isTrue);
    await cubit.restore();
    expect(cubit.state.handedOff, isTrue);
    expect(cubit.state.draft.completedLocally, isTrue);
  });

  test('Continue after restore failure does not overwrite the unread draft',
      () async {
    await repo.save(
      const OnboardingDraft(
        currentStep: 3,
        categories: ['trail'],
        difficulties: [],
        completedLocally: false,
      ),
    );
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: _FailingLoad(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
    await cubit.restore();
    expect(cubit.state.failure, isNotNull);
    await cubit.next();
    final draft = await repo.load();
    expect(draft.currentStep, 3);
    expect(draft.categories, ['trail']);
    expect(draft.completedLocally, isFalse);
  });

  test('in-flight persist after close does not throw', () async {
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: _DelayFirstSave(repo),
    );
    await cubit.restore();
    final pending = cubit.toggleCategory('peak');
    await cubit.skip();
    await cubit.close();
    await pending;
    expect((await repo.load()).completedLocally, isTrue);
  });
}

class _DelayedLoad extends LoadOnboardingDraft {
  _DelayedLoad(super.repository);

  @override
  Future<OnboardingDraft> call() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return super.call();
  }
}

class _FailingLoad extends LoadOnboardingDraft {
  _FailingLoad(super.repository);

  @override
  Future<OnboardingDraft> call() async {
    throw const Failure(
      code: 'server_error',
      message: 'Could not load onboarding draft',
    );
  }
}

class _DelayFirstSave extends SaveOnboardingDraft {
  _DelayFirstSave(super.repository);

  var _calls = 0;

  @override
  Future<void> call(OnboardingDraft draft) async {
    _calls++;
    if (_calls == 1) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    return super.call(draft);
  }
}
