import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';
import 'package:tarag/features/auth/domain/usecases/register_account.dart';
import 'package:tarag/features/auth/domain/usecases/request_password_reset.dart';
import 'package:tarag/features/auth/domain/usecases/reset_password.dart';
import 'package:tarag/features/auth/domain/usecases/restore_session.dart';
import 'package:tarag/features/auth/domain/usecases/sign_in.dart';
import 'package:tarag/features/auth/domain/usecases/sign_out.dart';
import 'package:tarag/features/auth/domain/usecases/sync_onboarding_draft.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeOnboardingRepository onboarding;
  late AuthBloc bloc;

  const session = AuthSession(
    id: '7',
    email: 'ada@example.com',
    displayName: 'Ada',
    homeRegion: 'CAR',
  );

  setUp(() {
    auth = FakeAuthRepository();
    onboarding = FakeOnboardingRepository();
    bloc = AuthBloc(
      restoreSession: RestoreSession(auth),
      registerAccount: RegisterAccount(auth, LoadOnboardingDraft(onboarding)),
      signIn: SignIn(auth),
      signOut: SignOut(auth),
      syncOnboarding: SyncOnboardingDraft(auth),
      requestPasswordReset: RequestPasswordReset(auth),
      resetPassword: ResetPassword(auth),
      onboarding: onboarding,
    );
  });

  tearDown(() => bloc.close());

  Future<AuthState> waitFor(bool Function(AuthState state) done) {
    if (done(bloc.state)) return Future.value(bloc.state);
    return bloc.stream.firstWhere(done);
  }

  test('initial state is unknown', () {
    expect(bloc.state.status, AuthStatus.unknown);
  });

  test('restore with no token emits unauthenticated', () async {
    auth.restoreResult = null;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
    expect(state.session, isNull);
  });

  test('restore with valid /me emits authenticated', () async {
    auth.restoreResult = session;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.id, '7');
    expect(state.session?.email, 'ada@example.com');
    expect(state.session?.cached, isFalse);
  });

  test('restore 401 emits unauthenticated', () async {
    auth.restoreResult = null;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
    expect(state.session, isNull);
  });

  test('restore offline emits authenticated cached session', () async {
    auth.restoreResult = const AuthSession.cached();
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.cached, isTrue);
  });

  test('register success emits authenticated and syncs', () async {
    onboarding.draft = const OnboardingDraft(
      currentStep: 4,
      categories: ['peak'],
      difficulties: ['major'],
      homeRegion: 'CAR',
      completedLocally: true,
    );
    auth.registerResult = session;
    bloc.add(
      const AuthRegisterSubmitted(
        displayName: 'Ada',
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    final state = await waitFor(
      (s) => s.status == AuthStatus.authenticated && auth.syncCalls == 1,
    );
    expect(state.session?.id, '7');
    expect(state.syncPending, isFalse);
    expect(auth.registerCalls, 1);
    expect(auth.lastRegister?['displayName'], 'Ada');
    expect(auth.lastRegister?['email'], 'ada@example.com');
    expect(auth.lastRegister?['password'], 'password1');
    expect(auth.lastRegister?['passwordConfirmation'], 'password1');
    expect(auth.lastRegister?['locationEvidenceConsent'], isTrue);
    expect(auth.lastRegister?['termsAccepted'], isTrue);
    expect(auth.lastRegister?['termsVersion'], '2026-12-26');
    expect(auth.lastRegister?['onboarding'], {
      'categories': ['peak'],
      'difficulties': ['major'],
      'home_region': 'CAR',
    });
  });

  test('register includes empty onboarding lists', () async {
    onboarding.draft = OnboardingDraft.initial();
    auth.registerResult = session;
    bloc.add(
      const AuthRegisterSubmitted(
        displayName: 'Ada',
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(auth.lastRegister?['onboarding'], {
      'categories': <String>[],
      'difficulties': <String>[],
      'home_region': null,
    });
  });

  test(
    'register sync failure stays authenticated and sets syncPending',
    () async {
      auth.registerResult = session;
      auth.syncError = const Failure(
        code: 'server_error',
        message: 'Could not sync onboarding',
      );
      bloc.add(
        const AuthRegisterSubmitted(
          displayName: 'Ada',
          email: 'ada@example.com',
          password: 'password1',
        ),
      );
      final state = await waitFor(
        (s) => s.status == AuthStatus.authenticated && s.syncPending,
      );
      expect(state.session?.id, '7');
      expect(state.syncPending, isTrue);
    },
  );

  test(
    'login generic failure emits failure with incorrect credentials',
    () async {
      auth.signInError = const Failure(
        code: 'unauthenticated',
        message: 'Login required',
      );
      bloc.add(
        const AuthSignInSubmitted(
          email: 'ada@example.com',
          password: 'wrong-password',
        ),
      );
      final state = await waitFor((s) => s.status == AuthStatus.failure);
      expect(state.failure?.message, 'Email or password is incorrect.');
    },
  );

  test('login rate limited maps to too many attempts', () async {
    auth.signInError = const Failure(
      code: 'rate_limited',
      message: 'Too Many Attempts.',
    );
    bloc.add(
      const AuthSignInSubmitted(
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.failure);
    expect(state.failure?.message, 'Too many attempts. Try again later.');
  });

  test('register rate limited maps to too many attempts', () async {
    auth.registerError = const Failure(
      code: 'rate_limited',
      message: 'Too Many Attempts.',
    );
    bloc.add(
      const AuthRegisterSubmitted(
        displayName: 'Ada',
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.failure);
    expect(state.failure?.message, 'Too many attempts. Try again later.');
  });

  test('restore with leftover draft retries sync', () async {
    auth.restoreResult = session;
    onboarding.draftExists = true;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.id, '7');
    expect(state.syncPending, isFalse);
    expect(auth.syncCalls, 1);
  });

  test('restore with no leftover draft does not call sync', () async {
    auth.restoreResult = session;
    onboarding.draftExists = false;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.id, '7');
    expect(auth.syncCalls, 0);
  });

  test(
    'restore retry failure stays authenticated with syncPending true',
    () async {
      auth.restoreResult = session;
      onboarding.draftExists = true;
      auth.syncError = const Failure(
        code: 'server_error',
        message: 'Could not sync onboarding',
      );
      bloc.add(const AuthRestoreRequested());
      final state = await waitFor((s) => s.status == AuthStatus.authenticated);
      expect(state.session?.id, '7');
      expect(state.syncPending, isTrue);
      expect(auth.syncCalls, 1);
    },
  );

  test('cached offline restore does not attempt sync', () async {
    auth.restoreResult = const AuthSession.cached();
    onboarding.draftExists = true;
    bloc.add(const AuthRestoreRequested());
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.cached, isTrue);
    expect(auth.syncCalls, 0);
  });

  test(
    'restore with live session stays authenticated when hasDraft throws',
    () async {
      auth.restoreResult = session;
      onboarding.hasDraftError = const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
      bloc.add(const AuthRestoreRequested());
      final state = await waitFor((s) => s.status == AuthStatus.authenticated);
      expect(state.session?.id, '7');
      expect(state.session?.cached, isFalse);
      expect(state.syncPending, isTrue);
    },
  );

  test('sign-in success emits authenticated and syncs', () async {
    auth.signInResult = session;
    onboarding.draftExists = true;
    bloc.add(
      const AuthSignInSubmitted(
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    final state = await waitFor(
      (s) => s.status == AuthStatus.authenticated && auth.syncCalls == 1,
    );
    expect(state.session?.id, '7');
    expect(state.syncPending, isFalse);
  });

  test('sign-in with no leftover draft does not call sync', () async {
    auth.signInResult = session;
    onboarding.draftExists = false;
    bloc.add(
      const AuthSignInSubmitted(
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.authenticated);
    expect(state.session?.id, '7');
    expect(auth.syncCalls, 0);
  });

  test('sync retry clears syncPending after success', () async {
    auth.registerResult = session;
    auth.syncError = const Failure(
      code: 'server_error',
      message: 'Could not sync onboarding',
    );
    bloc.add(
      const AuthRegisterSubmitted(
        displayName: 'Ada',
        email: 'ada@example.com',
        password: 'password1',
      ),
    );
    await waitFor((s) => s.status == AuthStatus.authenticated && s.syncPending);
    auth.syncError = null;
    bloc.add(const AuthSyncRetryRequested());
    final state = await waitFor(
      (s) => s.status == AuthStatus.authenticated && !s.syncPending,
    );
    expect(state.syncPending, isFalse);
    expect(auth.syncCalls, 2);
  });

  test('logout emits unauthenticated', () async {
    auth.restoreResult = session;
    bloc.add(const AuthRestoreRequested());
    await waitFor((s) => s.status == AuthStatus.authenticated);
    bloc.add(const AuthSignOutRequested());
    final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
    expect(state.session, isNull);
    expect(auth.signOutCalls, 1);
  });

  test('forgot password success emits unauthenticated', () async {
    bloc.add(const AuthForgotPasswordSubmitted(email: 'ada@example.com'));
    final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
    expect(state.failure, isNull);
    expect(auth.forgotEmails, ['ada@example.com']);
  });

  test('reset password success emits unauthenticated', () async {
    bloc.add(
      const AuthResetPasswordSubmitted(
        email: 'ada@example.com',
        token: 'plain-token',
        password: 'new-password',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.unauthenticated);
    expect(state.session, isNull);
  });

  test('reset password failure is generic', () async {
    auth.resetError = const Failure(
      code: 'validation',
      message: 'Could not reset the password.',
    );
    bloc.add(
      const AuthResetPasswordSubmitted(
        email: 'ada@example.com',
        token: 'bad-token',
        password: 'new-password',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.failure);
    expect(state.failure?.message, 'Could not reset the password.');
  });

  test('reset password rate limited maps to too many attempts', () async {
    auth.resetError = const Failure(
      code: 'rate_limited',
      message: 'Too Many Attempts.',
    );
    bloc.add(
      const AuthResetPasswordSubmitted(
        email: 'ada@example.com',
        token: 'plain-token',
        password: 'new-password',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.failure);
    expect(state.failure?.message, 'Too many attempts. Try again later.');
    expect(state.session, isNull);
  });

  test('reset password validation fields map to generic message', () async {
    auth.resetError = const Failure(
      code: 'validation',
      message: 'The given data was invalid.',
      fields: {
        'email': ['Could not reset the password.'],
      },
    );
    bloc.add(
      const AuthResetPasswordSubmitted(
        email: 'ada@example.com',
        token: 'bad-token',
        password: 'new-password',
      ),
    );
    final state = await waitFor((s) => s.status == AuthStatus.failure);
    expect(state.failure?.message, 'Could not reset the password.');
    expect(state.session, isNull);
  });
}

class FakeAuthRepository implements AuthRepository {
  AuthSession? restoreResult;
  AuthSession? registerResult;
  AuthSession? signInResult;
  Failure? signInError;
  Failure? registerError;
  Failure? syncError;
  Failure? resetError;
  int registerCalls = 0;
  int syncCalls = 0;
  int signOutCalls = 0;
  Map<String, Object?>? lastRegister;
  final List<String> forgotEmails = [];

  @override
  Future<AuthSession?> restore() async => restoreResult;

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
  }) async {
    registerCalls++;
    lastRegister = {
      'displayName': displayName,
      'email': email,
      'password': password,
      'passwordConfirmation': passwordConfirmation,
      'locationEvidenceConsent': locationEvidenceConsent,
      'termsAccepted': termsAccepted,
      'termsVersion': termsVersion,
      'onboarding': onboarding,
    };
    if (registerError != null) throw registerError!;
    return registerResult!;
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    return signInResult!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  Future<void> syncOnboarding() async {
    syncCalls++;
    if (syncError != null) throw syncError!;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    forgotEmails.add(email);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (resetError != null) throw resetError!;
  }
}

class FakeOnboardingRepository implements OnboardingRepository {
  OnboardingDraft draft = OnboardingDraft.initial();
  bool draftExists = false;
  Failure? hasDraftError;

  @override
  Future<OnboardingDraft> load() async => draft;

  @override
  Future<bool> hasDraft() async {
    if (hasDraftError != null) throw hasDraftError!;
    return draftExists;
  }

  @override
  Future<void> save(OnboardingDraft draft) async {
    this.draft = draft;
    draftExists = true;
  }

  @override
  Future<void> clear() async {
    draft = OnboardingDraft.initial();
    draftExists = false;
  }
}
