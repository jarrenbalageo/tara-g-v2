import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class SaveOnboardingDraft {
  SaveOnboardingDraft(this._repository);
  final OnboardingRepository _repository;
  Future<void> call(OnboardingDraft draft) => _repository.save(draft);
}