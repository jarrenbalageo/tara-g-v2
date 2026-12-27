import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

class CatalogRemoteDataSource {
  CatalogRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list({
    String? category,
    String? difficulty,
    String? cursor,
  }) {
    return _call(
      () => _api.get('/api/v1/destinations', query: {
        'category': ?category,
        'difficulty': ?difficulty,
        'cursor': ?cursor,
      }),
    );
  }

  Future<Map<String, dynamic>> show(String id) {
    return _call(() => _api.get('/api/v1/destinations/$id'));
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
