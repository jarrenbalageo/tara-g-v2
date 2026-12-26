import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

abstract class OnboardingRepository {
  Future<OnboardingDraft> load();
  Future<void> save(OnboardingDraft draft);
}