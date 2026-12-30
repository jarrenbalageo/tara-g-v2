import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

class TrailTwinRemoteDataSource {
  TrailTwinRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> getTwin(String period) =>
      _guard(() => _api.get('/api/v1/me/trail-twin/$period'));

  Future<Map<String, dynamic>> getRecap(String period) =>
      _guard(() => _api.get('/api/v1/me/recaps/$period'));

  Future<Map<String, dynamic>> createShare(String period) =>
      _guard(() => _api.post('/api/v1/me/recaps/$period/share'));

  Future<Map<String, dynamic>> updatePrivacy({
    bool? trailTwinOptIn,
    bool? publicRecaps,
  }) => _guard(
    () => _api.patch(
      '/api/v1/me/privacy',
      body: {
        'trail_twin_opt_in': ?trailTwinOptIn,
        'public_recaps': ?publicRecaps,
      },
    ),
  );

  Future<Map<String, dynamic>> _guard(
    Future<Map<String, dynamic>> Function() call,
  ) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } catch (error) {
      throw mapException(error);
    }
  }
}
