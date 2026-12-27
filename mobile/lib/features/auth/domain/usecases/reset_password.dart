import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';

class ResetPassword {
  ResetPassword(this._repository);
  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) {
    return _repository.resetPassword(
      email: email,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
