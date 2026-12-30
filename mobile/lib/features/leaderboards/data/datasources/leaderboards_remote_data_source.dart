import 'package:flutter/foundation.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

class LeaderboardsRemoteDataSource {
  LeaderboardsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> getBoard({
    required String period,
    required String scope,
    String? region,
    String? cursor,
  }) async {
    try {
      final params = <String, String>{'scope': scope};
      if (region != null && region.isNotEmpty) params['region'] = region;
      if (cursor != null && cursor.isNotEmpty) params['cursor'] = cursor;
      return await _api.get('/api/v1/leaderboards/$period', query: params);
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('LeaderboardsRemoteDataSource.getBoard: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load rankings',
      );
    }
  }

  Future<Map<String, dynamic>> getMyRank({
    required String period,
    required String scope,
    String? region,
  }) async {
    try {
      final params = <String, String>{'scope': scope};
      if (region != null && region.isNotEmpty) params['region'] = region;
      return await _api.get('/api/v1/leaderboards/$period/me', query: params);
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('LeaderboardsRemoteDataSource.getMyRank: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load your rank',
      );
    }
  }
}
