import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';

class RequestPasswordReset {
  RequestPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<void> call(String email) => _repository.requestPasswordReset(email);
}
