import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';

class SignOut {
  SignOut(this._repository);
  final AuthRepository _repository;
  Future<void> call() => _repository.signOut();
}
