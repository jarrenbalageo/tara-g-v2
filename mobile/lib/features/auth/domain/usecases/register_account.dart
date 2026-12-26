import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';

class RegisterAccount {
  RegisterAccount(this._repository, this._loadDraft);
  final AuthRepository _repository;
  final LoadOnboardingDraft _loadDraft;

  Future<AuthSession> call({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final draft = await _loadDraft();
    return _repository.register(
      displayName: displayName,
      email: email,
      password: password,
      passwordConfirmation: password,
      locationEvidenceConsent: true,
      termsAccepted: true,
      termsVersion: '2026-12-26',
      onboarding: {
        'categories': draft.categories,
        'difficulties': draft.difficulties,
        'home_region': draft.homeRegion,
      },
    );
  }
}
