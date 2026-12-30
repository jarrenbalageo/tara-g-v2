import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';

class GpsCapture {
  const GpsCapture({
    required this.idempotencyKey,
    required this.destinationId,
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.gpsFixAt,
    required this.deviceAt,
    required this.isMock,
    required this.deviceCompromised,
    required this.fixCount,
    required this.dwellSeconds,
    required this.createdAt,
    this.userId,
    this.uploadState = 'pending_upload',
  });

  final String idempotencyKey;
  final String destinationId;
  final double latitude;
  final double longitude;
  final double accuracyM;
  final DateTime gpsFixAt;
  final DateTime deviceAt;
  final bool isMock;
  final bool deviceCompromised;
  final int fixCount;
  final int dwellSeconds;
  final DateTime createdAt;
  final String? userId;
  final String uploadState;
}

class GpsQueue {
  GpsQueue(this._db);

  static const expiry = Duration(days: 7);

  final AppDatabase _db;

  Future<void> enqueue(GpsCapture capture) async {
    final existing = await (_db.select(_db.queuedGpsEvidence)
          ..where((t) => t.idempotencyKey.equals(capture.idempotencyKey)))
        .getSingleOrNull();
    if (existing != null) return;

    final created = capture.createdAt.toUtc();
    await _db.into(_db.queuedGpsEvidence).insert(
      QueuedGpsEvidenceCompanion.insert(
        idempotencyKey: capture.idempotencyKey,
        userId: Value(capture.userId),
        destinationId: capture.destinationId,
        latitude: capture.latitude,
        longitude: capture.longitude,
        accuracyM: capture.accuracyM,
        gpsFixAt: capture.gpsFixAt.toUtc().toIso8601String(),
        deviceAt: capture.deviceAt.toUtc().toIso8601String(),
        expiresAt: created.add(expiry).toIso8601String(),
        createdAt: created.toIso8601String(),
      ),
    );
    await (_db.update(_db.queuedGpsEvidence)
          ..where((t) => t.idempotencyKey.equals(capture.idempotencyKey)))
        .write(
      QueuedGpsEvidenceCompanion(
        isMock: Value(capture.isMock ? 1 : 0),
        deviceCompromised: Value(capture.deviceCompromised ? 1 : 0),
        fixCount: Value(capture.fixCount),
        dwellSeconds: Value(capture.dwellSeconds),
        uploadState: const Value('pending_upload'),
      ),
    );
  }

  Future<List<GpsCapture>> pending({DateTime? now, String? userId}) async {
    await dropExpired(now: now);
    final query = _db.select(_db.queuedGpsEvidence)
      ..where((t) => t.uploadState.equals('pending_upload'));
    if (userId != null) {
      query.where((t) => t.userId.equals(userId));
    }
    final rows = await query.get();
    return [for (final row in rows) _map(row)];
  }

  Future<void> dropExpired({DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).toUtc().toIso8601String();
    await (_db.delete(_db.queuedGpsEvidence)
          ..where((t) => t.expiresAt.isSmallerOrEqualValue(cutoff)))
        .go();
  }

  Future<void> remove(String idempotencyKey) {
    return (_db.delete(_db.queuedGpsEvidence)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .go();
  }

  GpsCapture _map(QueuedGpsEvidenceData row) {
    return GpsCapture(
      idempotencyKey: row.idempotencyKey,
      destinationId: row.destinationId,
      latitude: row.latitude,
      longitude: row.longitude,
      accuracyM: row.accuracyM,
      gpsFixAt: DateTime.parse(row.gpsFixAt),
      deviceAt: DateTime.parse(row.deviceAt),
      isMock: row.isMock == 1,
      deviceCompromised: row.deviceCompromised == 1,
      fixCount: row.fixCount,
      dwellSeconds: row.dwellSeconds,
      createdAt: DateTime.parse(row.createdAt),
      userId: row.userId,
      uploadState: row.uploadState,
    );
  }
}
