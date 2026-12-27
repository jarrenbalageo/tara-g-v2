sealed class AuthEvent {
  const AuthEvent();
}

class AuthRestoreRequested extends AuthEvent {
  const AuthRestoreRequested();
}

class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.displayName,
    required this.email,
    required this.password,
  });
  final String displayName;
  final String email;
  final String password;
}

class AuthSignInSubmitted extends AuthEvent {
  const AuthSignInSubmitted({required this.email, required this.password});
  final String email;
  final String password;
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthSyncRetryRequested extends AuthEvent {
  const AuthSyncRetryRequested();
}

class AuthForgotPasswordSubmitted extends AuthEvent {
  const AuthForgotPasswordSubmitted({required this.email});
  final String email;
}

class AuthResetPasswordSubmitted extends AuthEvent {
  const AuthResetPasswordSubmitted({
    required this.email,
    required this.token,
    required this.password,
  });
  final String email;
  final String token;
  final String password;
}
