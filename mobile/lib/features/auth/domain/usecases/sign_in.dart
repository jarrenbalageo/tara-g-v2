import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';

class SignIn {
  SignIn(this._repository);
  final AuthRepository _repository;

  Future<AuthSession> call({
    required String email,
    required String password,
  }) {
    return _repository.signIn(email: email, password: password);
  }
}
