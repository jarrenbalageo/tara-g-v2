import 'package:flutter/foundation.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';

class WhatsNextRemoteDataSource {
  WhatsNextRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> pick(WhatsNextFilter filter) async {
    try {
      return await _api.post('/api/v1/discovery/pick', body: filter.toJson());
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('WhatsNextRemoteDataSource.pick: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not pick a destination',
      );
    }
  }

  Future<Map<String, dynamic>> fetchDestination(String id) async {
    try {
      return await _api.get('/api/v1/destinations/$id');
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('WhatsNextRemoteDataSource.fetch: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load destination',
      );
    }
  }

  Future<void> save(String destinationId) async {
    try {
      await _api.put('/api/v1/me/saved-destinations/$destinationId');
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('WhatsNextRemoteDataSource.save: $error\n$stackTrace');
      throw const Failure(code: 'server_error', message: 'Could not save');
    }
  }

  Future<void> unsave(String destinationId) async {
    try {
      await _api.delete('/api/v1/me/saved-destinations/$destinationId');
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('WhatsNextRemoteDataSource.unsave: $error\n$stackTrace');
      throw const Failure(code: 'server_error', message: 'Could not unsave');
    }
  }

  Future<Map<String, dynamic>> saved() async {
    try {
      return await _api.get('/api/v1/me/saved-destinations');
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('WhatsNextRemoteDataSource.saved: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load saved climbs',
      );
    }
  }
}
