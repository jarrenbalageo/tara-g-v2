import 'package:tarag/features/auth/domain/entities/auth_session.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';

class RestoreSession {
  RestoreSession(this._repository);
  final AuthRepository _repository;
  Future<AuthSession?> call() => _repository.restore();
}
