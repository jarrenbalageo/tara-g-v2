import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';

class TrackRecordsRemoteDataSource {
  TrackRecordsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> createManual({
    required String destinationId,
    required String loggedAtIso,
    required String idempotencyKey,
  }) {
    return _call(
      () => _api.post(
        '/api/v1/check-ins/manual',
        body: {
          'destination_id': destinationId,
          'logged_at': loggedAtIso,
          'idempotency_key': idempotencyKey,
        },
        idempotencyKey: idempotencyKey,
      ),
    );
  }

  Future<Map<String, dynamic>> createGps({
    required String destinationId,
    required GpsReading reading,
    required String loggedAtIso,
    required String idempotencyKey,
  }) {
    return _call(
      () => _api.post(
        '/api/v1/check-ins/gps',
        body: {
          'destination_id': destinationId,
          'latitude': reading.latitude,
          'longitude': reading.longitude,
          'accuracy_m': reading.accuracyM,
          'gps_fix_at': reading.gpsFixAt.toUtc().toIso8601String(),
          'device_at': reading.deviceAt.toUtc().toIso8601String(),
          'logged_at': loggedAtIso,
          'is_mock': reading.isMock,
          'device_compromised': reading.deviceCompromised,
          'fix_count': reading.fixCount,
          'dwell_seconds': reading.dwellSeconds,
          'idempotency_key': idempotencyKey,
        },
        idempotencyKey: idempotencyKey,
      ),
    );
  }

  Future<Map<String, dynamic>> listMine() {
    return _call(() => _api.get('/api/v1/me/check-ins'));
  }

  Future<Map<String, dynamic>> stats() {
    return _call(() => _api.get('/api/v1/me/stats'));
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
