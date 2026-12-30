import 'package:flutter/foundation.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_local_data_source.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_remote_data_source.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/domain/repositories/track_records_repository.dart';

const trackRecordsFeature = 'track_records';
const manualCheckInOperation = 'manual_check_in';

class TrackRecordsRepositoryImpl implements TrackRecordsRepository {
  TrackRecordsRepositoryImpl({
    required this.remote,
    required this.local,
    required this.outbox,
    required this.gpsQueue,
    required this.connectivity,
    this.currentUserId,
  });

  final TrackRecordsRemoteDataSource remote;
  final TrackRecordsLocalDataSource local;
  final OutboxStore outbox;
  final GpsQueue gpsQueue;
  final ConnectivityMonitor connectivity;
  final Future<String?> Function()? currentUserId;

  @override
  Future<TrackRecord> logManual({
    required String destinationId,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) async {
    try {
      final userId = await currentUserId?.call();
      final pending = TrackRecord(
        id: idempotencyKey,
        idempotencyKey: idempotencyKey,
        destinationId: destinationId,
        method: 'manual',
        verificationStatus: 'not_required',
        loggedAt: loggedAt,
        uploadState: 'pending_upload',
      );
      await local.upsertRecord(pending, userId: userId);
      await outbox.enqueue(
        feature: trackRecordsFeature,
        operation: manualCheckInOperation,
        payload: {
          'destination_id': destinationId,
          'logged_at': loggedAt.toUtc().toIso8601String(),
          'idempotency_key': idempotencyKey,
        },
        idempotencyKey: idempotencyKey,
        userId: userId,
      );
      if (await _isOnline()) {
        try {
          return await _syncManual(pending, userId: userId);
        } on Failure catch (failure) {
          if (!_keepPendingOn(failure)) rethrow;
        }
      }
      return pending;
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('TrackRecordsRepositoryImpl.logManual: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not save visit',
      );
    }
  }

  @override
  Future<TrackRecord> submitGps({
    required String destinationId,
    required GpsReading reading,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) async {
    try {
      final userId = await currentUserId?.call();
      if (await _isOnline()) {
        try {
          final json = await remote.createGps(
            destinationId: destinationId,
            reading: reading,
            loggedAtIso: loggedAt.toUtc().toIso8601String(),
            idempotencyKey: idempotencyKey,
          );
          final data = _dataMap(json, 'Could not save check-in');
          await local.markSynced(idempotencyKey, data, userId: userId);
          return TrackRecord.fromJson({
            ...data,
            'idempotency_key': idempotencyKey,
            'upload_state': 'synced',
          });
        } on Failure catch (failure) {
          if (!_keepPendingOn(failure)) rethrow;
        }
      }
      final pending = TrackRecord(
        id: idempotencyKey,
        idempotencyKey: idempotencyKey,
        destinationId: destinationId,
        method: 'gps',
        verificationStatus: 'pending',
        loggedAt: loggedAt,
        uploadState: 'pending_upload',
      );
      await gpsQueue.enqueue(
        GpsCapture(
          idempotencyKey: idempotencyKey,
          destinationId: destinationId,
          latitude: reading.latitude,
          longitude: reading.longitude,
          accuracyM: reading.accuracyM,
          gpsFixAt: reading.gpsFixAt,
          deviceAt: reading.deviceAt,
          isMock: reading.isMock,
          deviceCompromised: reading.deviceCompromised,
          fixCount: reading.fixCount,
          dwellSeconds: reading.dwellSeconds,
          createdAt: reading.gpsFixAt,
          userId: userId,
        ),
      );
      await local.upsertRecord(pending, userId: userId);
      return pending;
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('TrackRecordsRepositoryImpl.submitGps: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not save check-in',
      );
    }
  }

  @override
  Future<List<TrackRecord>> listRecords() async {
    try {
      final userId = await currentUserId?.call();
      try {
        final json = await remote.listMine();
        for (final item in _dataList(json)) {
          await local.markSynced('${item['id'] ?? ''}', item, userId: userId);
        }
        return await local.listAll(userId: userId);
      } on Failure catch (failure) {
        if (!_keepPendingOn(failure)) rethrow;
        final cached = await local.listAll(userId: userId);
        if (cached.isEmpty) rethrow;
        return cached;
      }
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('TrackRecordsRepositoryImpl.listRecords: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load records',
      );
    }
  }

  @override
  Future<TrackRecordStats> stats() async {
    try {
      try {
        final json = await remote.stats();
        return TrackRecordStats.fromJson(_dataMap(json, 'Could not load stats'));
      } on Failure catch (failure) {
        if (!_keepPendingOn(failure)) rethrow;
        final userId = await currentUserId?.call();
        final records = await local.listAll(userId: userId);
        final now = DateTime.now();
        var currentMonthPoints = 0;
        var totalPoints = 0;
        for (final record in records) {
          totalPoints += record.awardedPoints;
          if (record.loggedAt.year == now.year &&
              record.loggedAt.month == now.month) {
            currentMonthPoints += record.awardedPoints;
          }
        }
        return TrackRecordStats(
          verifiedCount: records
              .where((r) => r.verificationStatus == 'verified')
              .length,
          manualCount: records.where((r) => r.method == 'manual').length,
          currentMonthPoints: currentMonthPoints,
          totalPoints: totalPoints,
        );
      }
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('TrackRecordsRepositoryImpl.stats: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load stats',
      );
    }
  }

  /// OutboxProcessor handler for queued manual check-ins.
  Future<void> syncManualEntry(OutboxEntry entry) async {
    final pending = TrackRecord(
      id: entry.idempotencyKey,
      idempotencyKey: entry.idempotencyKey,
      destinationId: '${entry.payload['destination_id'] ?? ''}',
      method: 'manual',
      verificationStatus: 'not_required',
      loggedAt: DateTime.parse(
        '${entry.payload['logged_at'] ?? DateTime.now().toUtc().toIso8601String()}',
      ),
    );
    await _syncManual(pending, userId: entry.userId);
  }

  /// SyncCoordinator upload for queued GPS captures.
  Future<void> uploadGpsCapture(GpsCapture capture) async {
    final reading = GpsReading(
      latitude: capture.latitude,
      longitude: capture.longitude,
      accuracyM: capture.accuracyM,
      gpsFixAt: capture.gpsFixAt,
      deviceAt: capture.deviceAt,
      isMock: capture.isMock,
      deviceCompromised: capture.deviceCompromised,
      fixCount: capture.fixCount,
      dwellSeconds: capture.dwellSeconds,
    );
    final json = await remote.createGps(
      destinationId: capture.destinationId,
      reading: reading,
      loggedAtIso: capture.gpsFixAt.toUtc().toIso8601String(),
      idempotencyKey: capture.idempotencyKey,
    );
    await local.markSynced(
      capture.idempotencyKey,
      _dataMap(json, 'Could not save check-in'),
      userId: capture.userId,
    );
  }

  Future<TrackRecord> _syncManual(
    TrackRecord pending, {
    String? userId,
  }) async {
    final json = await remote.createManual(
      destinationId: pending.destinationId,
      loggedAtIso: pending.loggedAt.toUtc().toIso8601String(),
      idempotencyKey: pending.idempotencyKey,
    );
    final data = _dataMap(json, 'Could not save visit');
    await local.markSynced(pending.idempotencyKey, data, userId: userId);
    await outbox.markSynced(pending.idempotencyKey);
    return TrackRecord.fromJson({
      ...data,
      'idempotency_key': pending.idempotencyKey,
      'upload_state': 'synced',
    });
  }

  Map<String, dynamic> _dataMap(Map<String, dynamic> json, String message) {
    final data = json['data'];
    if (data is! Map) {
      throw Failure(code: 'server_error', message: message);
    }
    return Map<String, dynamic>.from(data);
  }

  List<Map<String, dynamic>> _dataList(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not load records',
      );
    }
    return [
      for (final item in data)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  bool _keepPendingOn(Failure failure) =>
      failure.code == 'offline' || failure.code == 'timeout';

  Future<bool> _isOnline() async {
    try {
      return await connectivity.isOnline.timeout(
        const Duration(seconds: 2),
        onTimeout: () => true,
      );
    } catch (_) {
      return true;
    }
  }
}
