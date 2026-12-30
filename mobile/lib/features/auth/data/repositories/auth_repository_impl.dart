import 'package:flutter/foundation.dart';

import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remote,
    required this.tokens,
    required this.onboarding,
    this.onSignedOut,
  });

  final AuthRemoteDataSource remote;
  final SecureTokenStore tokens;
  final OnboardingRepository onboarding;
  final Future<void> Function()? onSignedOut;

  @override
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool locationEvidenceConsent,
    required bool termsAccepted,
    required String termsVersion,
    Map<String, dynamic>? onboarding,
  }) {
    return _authenticate(
      () => remote.register({
        'display_name': displayName,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'location_evidence_consent': locationEvidenceConsent,
        'terms_accepted': termsAccepted,
        'terms_version': termsVersion,
        'onboarding': ?onboarding,
      }),
    );
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) {
    return _authenticate(
      () => remote.login({'email': email, 'password': password}),
    );
  }

  @override
  Future<AuthSession?> restore() async {
    try {
      final token = await tokens.read();
      if (token == null || token.isEmpty) return null;
      try {
        final json = await remote.me();
        final session = _sessionFromMe(json);
        if (session.id.isNotEmpty) {
          await tokens.writeUserId(session.id);
        }
        return session;
      } on Failure catch (failure) {
        if (failure.code == 'unauthenticated') {
          await tokens.clear();
          return null;
        }
        return const AuthSession.cached();
      } catch (error, stackTrace) {
        debugPrint('AuthRepositoryImpl.restore: $error\n$stackTrace');
        return const AuthSession.cached();
      }
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.restore: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not restore session',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      try {
        await remote.logout();
      } catch (_) {
        // Always drop the local token after a logout attempt.
      }
      await tokens.clear();
      await onSignedOut?.call();
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.signOut: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not sign out',
      );
    }
  }

  @override
  Future<void> syncOnboarding() async {
    try {
      if (!await onboarding.hasDraft()) return;
      final draft = await onboarding.load();
      await remote.syncOnboarding({
        'categories': draft.categories,
        'difficulties': draft.difficulties,
        'home_region': draft.homeRegion,
      });
      await onboarding.clear();
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.syncOnboarding: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not sync onboarding',
      );
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await remote.forgotPassword({'email': email});
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.requestPasswordReset: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not request password reset',
      );
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await remote.resetPassword({
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.resetPassword: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not reset the password.',
      );
    }
  }

  Future<AuthSession> _authenticate(
    Future<Map<String, dynamic>> Function() send,
  ) async {
    try {
      final json = await send();
      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw const Failure(
          code: 'server_error',
          message: 'Invalid auth response',
        );
      }
      final token = data['token'];
      if (token is! String || token.isEmpty) {
        throw const Failure(
          code: 'server_error',
          message: 'Invalid auth response',
        );
      }
      await tokens.write(token);
      final session = _sessionFromUser(data['user']);
      if (session.id.isNotEmpty) {
        await tokens.writeUserId(session.id);
      }
      return session;
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('AuthRepositoryImpl.authenticate: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not authenticate',
      );
    }
  }

  AuthSession _sessionFromMe(Map<String, dynamic> json) {
    return _sessionFromUser(json['data']);
  }

  AuthSession _sessionFromUser(Object? raw) {
    if (raw is! Map) {
      throw const Failure(
        code: 'server_error',
        message: 'Invalid auth response',
      );
    }
    final user = Map<String, dynamic>.from(raw);
    return AuthSession(
      id: '${user['id'] ?? ''}',
      email: user['email'] as String? ?? '',
      displayName: user['display_name'] as String? ?? '',
      homeRegion: user['home_region'] as String?,
      emailVerifiedAt: user['email_verified_at'] as String?,
    );
  }
}
