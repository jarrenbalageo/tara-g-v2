import 'package:flutter/foundation.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

class TripRoomRemoteDataSource {
  TripRoomRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list({String? status}) => _guard(
    () => _api.get(
      '/api/v1/trip-rooms',
      query: status == null ? null : {'status': status},
    ),
  );

  Future<Map<String, dynamic>> get(String id) =>
      _guard(() => _api.get('/api/v1/trip-rooms/$id'));

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) =>
      _guard(() => _api.post('/api/v1/trip-rooms', body: body));

  Future<Map<String, dynamic>> lock(String id) =>
      _guard(() => _api.post('/api/v1/trip-rooms/$id/lock'));

  Future<Map<String, dynamic>> complete(String id) =>
      _guard(() => _api.post('/api/v1/trip-rooms/$id/complete'));

  Future<Map<String, dynamic>> cancel(String id) =>
      _guard(() => _api.post('/api/v1/trip-rooms/$id/cancel'));

  Future<Map<String, dynamic>> leave(String id) =>
      _guard(() => _api.post('/api/v1/trip-rooms/$id/leave'));

  Future<Map<String, dynamic>> join(String token) => _guard(
    () => _api.post('/api/v1/trip-rooms/join', body: {'token': token}),
  );

  Future<Map<String, dynamic>> rotateInvite(
    String id,
    Map<String, dynamic> body,
  ) => _guard(
    () => _api.post('/api/v1/trip-rooms/$id/invite/rotate', body: body),
  );

  Future<Map<String, dynamic>> addAddon(
    String roomId,
    Map<String, dynamic> body,
  ) => _guard(() => _api.post('/api/v1/trip-rooms/$roomId/addons', body: body));

  Future<Map<String, dynamic>> selectAddon(String roomId, String addonId) =>
      _guard(
        () => _api.post('/api/v1/trip-rooms/$roomId/addons/$addonId/select'),
      );

  Future<Map<String, dynamic>> deselectAddon(String roomId, String addonId) =>
      _guard(
        () => _api.delete('/api/v1/trip-rooms/$roomId/addons/$addonId/select'),
      );

  Future<void> markAttendance(String roomId, Map<String, dynamic> body) async {
    await _guard(
      () => _api.post('/api/v1/trip-rooms/$roomId/attendance', body: body),
    );
  }

  Future<void> confirmAttendance(
    String roomId,
    Map<String, dynamic> body,
  ) async {
    await _guard(
      () => _api.post(
        '/api/v1/trip-rooms/$roomId/attendance/confirm',
        body: body,
      ),
    );
  }

  Future<void> report(String roomId, Map<String, dynamic> body) async {
    await _guard(
      () => _api.post('/api/v1/trip-rooms/$roomId/reports', body: body),
    );
  }

  Future<void> block(String userId) async {
    await _guard(() => _api.post('/api/v1/users/$userId/blocks'));
  }

  Future<void> unblock(String userId) async {
    await _guard(() => _api.delete('/api/v1/users/$userId/blocks/$userId'));
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('TripRoomRemoteDataSource: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load trip room',
      );
    }
  }
}
