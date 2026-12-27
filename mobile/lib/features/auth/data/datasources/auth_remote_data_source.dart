import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> register(Map<String, dynamic> body) {
    return _call(() => _api.post('/api/v1/auth/register', body: body));
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> body) {
    return _call(() => _api.post('/api/v1/auth/login', body: body));
  }

  Future<Map<String, dynamic>> logout() {
    return _call(() => _api.post('/api/v1/auth/logout'));
  }

  Future<Map<String, dynamic>> me() {
    return _call(() => _api.get('/api/v1/me'));
  }

  Future<Map<String, dynamic>> syncOnboarding(Map<String, dynamic> body) {
    return _call(() => _api.put('/api/v1/me/onboarding', body: body));
  }

  Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> body) {
    return _call(() => _api.post('/api/v1/auth/forgot-password', body: body));
  }

  Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> body) {
    return _call(() => _api.post('/api/v1/auth/reset-password', body: body));
  }

  Future<Map<String, dynamic>> _call(
    Future<Map<String, dynamic>> Function() send,
  ) async {
    try {
      return await send();
    } on Failure {
      rethrow;
    } catch (error) {
      throw Failure(code: 'server_error', message: error.toString());
    }
  }
}
