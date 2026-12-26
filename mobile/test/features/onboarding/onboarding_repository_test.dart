import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

void main() {
  late AppDatabase db;
  late OnboardingRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = OnboardingRepositoryImpl(OnboardingLocalDataSource(db));
  });

  tearDown(() => db.close());

  test('missing draft loads initial step 1', () async {
    final draft = await repo.load();
    expect(draft.currentStep, 1);
    expect(draft.categories, isEmpty);
    expect(draft.completedLocally, isFalse);
  });

  test('save then load restores selections and step', () async {
    await repo.save(
      const OnboardingDraft(
        currentStep: 3,
        categories: ['peak'],
        difficulties: ['major'],
        homeRegion: 'CAR',
        completedLocally: false,
      ),
    );
    final draft = await repo.load();
    expect(draft.currentStep, 3);
    expect(draft.categories, ['peak']);
    expect(draft.difficulties, ['major']);
    expect(draft.homeRegion, 'CAR');
  });
}
