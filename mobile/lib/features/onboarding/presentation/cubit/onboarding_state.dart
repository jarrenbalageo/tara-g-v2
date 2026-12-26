import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

class OnboardingState {
  const OnboardingState({
    required this.draft,
    required this.loading,
    this.failure,
    required this.handedOff,
  });

  final OnboardingDraft draft;
  final bool loading;
  final Failure? failure;
  final bool handedOff;

  OnboardingState copyWith({
    OnboardingDraft? draft,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    bool? handedOff,
  }) {
    return OnboardingState(
      draft: draft ?? this.draft,
      loading: loading ?? this.loading,
      failure: clearFailure ? null : (failure ?? this.failure),
      handedOff: handedOff ?? this.handedOff,
    );
  }
}
