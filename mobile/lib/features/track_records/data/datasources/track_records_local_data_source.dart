import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';

class TrackRecordsLocalDataSource {
  TrackRecordsLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<TrackRecord>> listAll() async {
    final rows =
        await (_db.select(_db.cachedCheckins)
              ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)]))
            .get();
    return [for (final row in rows) _fromRow(row)];
  }

  Future<void> upsertRecord(TrackRecord record) async {
    await _db
        .into(_db.cachedCheckins)
        .insertOnConflictUpdate(
          CachedCheckinsCompanion.insert(
            id: record.id,
            destinationId: record.destinationId,
            method: record.method,
            verificationStatus: record.verificationStatus,
            loggedAt: record.loggedAt.toUtc().toIso8601String(),
            awardedPoints: Value(record.awardedPoints),
            synchronized: Value(record.isPending ? 0 : 1),
            uploadState: Value(record.uploadState),
            payload: jsonEncode(record.toJson()),
          ),
        );
  }

  /// Replaces the pending row keyed by [localId] with the synced server record.
  Future<void> markSynced(String localId, Map<String, dynamic> serverJson) async {
    final record = TrackRecord.fromJson({
      ...serverJson,
      'idempotency_key': localId,
      'upload_state': 'synced',
    });
    if (record.id != localId) {
      await (_db.delete(_db.cachedCheckins)..where((t) => t.id.equals(localId))).go();
    }
    await upsertRecord(record);
  }

  TrackRecord _fromRow(CachedCheckin row) {
    final decoded = jsonDecode(row.payload);
    final map = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{};
    map.putIfAbsent('id', () => row.id);
    map.putIfAbsent('destination_id', () => row.destinationId);
    map.putIfAbsent('method', () => row.method);
    map.putIfAbsent('verification_status', () => row.verificationStatus);
    map.putIfAbsent('logged_at', () => row.loggedAt);
    map.putIfAbsent('awarded_points', () => row.awardedPoints);
    map['upload_state'] = row.uploadState;
    return TrackRecord.fromJson(map);
  }
}
