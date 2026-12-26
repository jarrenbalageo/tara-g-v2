import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/auth/domain/entities/auth_session.dart';

enum AuthStatus { unknown, unauthenticated, submitting, authenticated, failure }

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.failure,
    this.syncPending = false,
  });
  final AuthStatus status;
  final AuthSession? session;
  final Failure? failure;
  final bool syncPending;
}
