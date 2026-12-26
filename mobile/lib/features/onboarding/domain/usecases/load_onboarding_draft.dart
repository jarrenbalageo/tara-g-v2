import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class LoadOnboardingDraft {
  LoadOnboardingDraft(this._repository);
  final OnboardingRepository _repository;
  Future<OnboardingDraft> call() => _repository.load();
}