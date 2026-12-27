import 'package:tarag/features/auth/domain/entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool locationEvidenceConsent,
    required bool termsAccepted,
    required String termsVersion,
    Map<String, dynamic>? onboarding,
  });

  Future<AuthSession> signIn({
    required String email,
    required String password,
  });

  Future<AuthSession?> restore();

  Future<void> signOut();

  Future<void> syncOnboarding();

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  });
}
