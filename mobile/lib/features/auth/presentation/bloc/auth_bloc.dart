import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/usecases/register_account.dart';
import 'package:tarag/features/auth/domain/usecases/request_password_reset.dart';
import 'package:tarag/features/auth/domain/usecases/reset_password.dart';
import 'package:tarag/features/auth/domain/usecases/restore_session.dart';
import 'package:tarag/features/auth/domain/usecases/sign_in.dart';
import 'package:tarag/features/auth/domain/usecases/sign_out.dart';
import 'package:tarag/features/auth/domain/usecases/sync_onboarding_draft.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_event.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_state.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._restoreSession,
    required this._registerAccount,
    required this._signIn,
    required this._signOut,
    required this._syncOnboarding,
    required this._requestPasswordReset,
    required this._resetPassword,
    required this._onboarding,
  }) : super(const AuthState(status: AuthStatus.unknown)) {
    on<AuthRestoreRequested>(_onRestore);
    on<AuthRegisterSubmitted>(_onRegister);
    on<AuthSignInSubmitted>(_onSignIn);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthSyncRetryRequested>(_onSyncRetry);
    on<AuthForgotPasswordSubmitted>(_onForgotPassword);
    on<AuthResetPasswordSubmitted>(_onResetPassword);
  }

  final RestoreSession _restoreSession;
  final RegisterAccount _registerAccount;
  final SignIn _signIn;
  final SignOut _signOut;
  final SyncOnboardingDraft _syncOnboarding;
  final RequestPasswordReset _requestPasswordReset;
  final ResetPassword _resetPassword;
  final OnboardingRepository _onboarding;

  Future<void> _onRestore(
    AuthRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final session = await _restoreSession();
      if (isClosed) return;
      if (session == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }
      if (!session.cached) {
        await _emitAuthenticatedIfDraft(session, emit);
        return;
      }
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(AuthState(status: AuthStatus.failure, failure: failure));
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(
            code: 'server_error',
            message: 'Could not restore session',
          ),
        ),
      );
    }
  }

  Future<void> _onRegister(
    AuthRegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final session = await _registerAccount(
        displayName: event.displayName,
        email: event.email,
        password: event.password,
      );
      await _emitAuthenticatedAfterSync(session, emit);
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.failure,
          failure: _mapAuthFailure(failure),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(
            code: 'server_error',
            message: 'Could not create the account',
          ),
        ),
      );
    }
  }

  Future<void> _onSignIn(
    AuthSignInSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final session = await _signIn(
        email: event.email,
        password: event.password,
      );
      await _emitAuthenticatedIfDraft(session, emit);
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.failure,
          failure: _mapAuthFailure(failure, signIn: true),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(code: 'server_error', message: 'Could not sign in'),
        ),
      );
    }
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _signOut();
      if (isClosed) return;
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(AuthState(status: AuthStatus.failure, failure: failure));
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(code: 'server_error', message: 'Could not sign out'),
        ),
      );
    }
  }

  Future<void> _onSyncRetry(
    AuthSyncRetryRequested event,
    Emitter<AuthState> emit,
  ) async {
    final session = state.session;
    if (state.status != AuthStatus.authenticated || session == null) return;
    await _emitAuthenticatedAfterSync(session, emit);
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      await _requestPasswordReset(event.email);
      if (isClosed) return;
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.failure,
          failure: _mapAuthFailure(failure),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(
            code: 'server_error',
            message: 'Could not request password reset',
          ),
        ),
      );
    }
  }

  Future<void> _onResetPassword(
    AuthResetPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      await _resetPassword(
        email: event.email,
        token: event.token,
        password: event.password,
        passwordConfirmation: event.password,
      );
      if (isClosed) return;
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.failure,
          failure: _mapResetFailure(failure),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const AuthState(
          status: AuthStatus.failure,
          failure: Failure(
            code: 'server_error',
            message: 'Could not reset the password.',
          ),
        ),
      );
    }
  }

  Future<void> _emitAuthenticatedIfDraft(
    AuthSession session,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (await _onboarding.hasDraft()) {
        await _emitAuthenticatedAfterSync(session, emit);
        return;
      }
    } catch (_) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          session: session,
          syncPending: true,
        ),
      );
      return;
    }
    if (isClosed) return;
    emit(AuthState(status: AuthStatus.authenticated, session: session));
  }

  Future<void> _emitAuthenticatedAfterSync(
    AuthSession session,
    Emitter<AuthState> emit,
  ) async {
    var syncPending = false;
    try {
      await _syncOnboarding();
    } catch (_) {
      syncPending = true;
    }
    if (isClosed) return;
    emit(
      AuthState(
        status: AuthStatus.authenticated,
        session: session,
        syncPending: syncPending,
      ),
    );
  }

  Failure _mapAuthFailure(Failure failure, {bool signIn = false}) {
    if (signIn && failure.code == 'unauthenticated') {
      return Failure(
        code: failure.code,
        message: 'Email or password is incorrect.',
        requestId: failure.requestId,
        fields: failure.fields,
      );
    }
    if (failure.code == 'rate_limited') {
      return Failure(
        code: failure.code,
        message: 'Too many attempts. Try again later.',
        requestId: failure.requestId,
        fields: failure.fields,
      );
    }
    return failure;
  }

  Failure _mapResetFailure(Failure failure) {
    final mapped = _mapAuthFailure(failure);
    if (mapped.code != 'validation') return mapped;
    const generic = 'Could not reset the password.';
    final inFields = mapped.fields.values.any(
      (messages) => messages.contains(generic),
    );
    if (mapped.message == generic || inFields) {
      return Failure(
        code: mapped.code,
        message: generic,
        requestId: mapped.requestId,
        fields: mapped.fields,
      );
    }
    return mapped;
  }
}
