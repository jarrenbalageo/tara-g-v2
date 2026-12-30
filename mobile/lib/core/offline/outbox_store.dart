import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';

class OutboxEntry {
  const OutboxEntry({
    required this.id,
    required this.feature,
    required this.operation,
    required this.idempotencyKey,
    required this.payload,
    required this.synchronized,
    this.userId,
    this.lastError,
  });

  final String id;
  final String feature;
  final String operation;
  final String idempotencyKey;
  final Map<String, dynamic> payload;
  final bool synchronized;
  final String? userId;
  final String? lastError;
}

class OutboxStore {
  OutboxStore(this._db);

  final AppDatabase _db;

  Future<OutboxEntry> enqueue({
    required String feature,
    required String operation,
    required Map<String, dynamic> payload,
    required String idempotencyKey,
    String? userId,
    DateTime? expiresAt,
  }) async {
    final existing = await (_db.select(_db.outboxMutations)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .getSingleOrNull();
    if (existing != null) return _map(existing);

    final now = DateTime.now().toUtc().toIso8601String();
    await _db.into(_db.outboxMutations).insert(
      OutboxMutationsCompanion.insert(
        id: idempotencyKey,
        userId: Value(userId),
        feature: feature,
        operation: operation,
        idempotencyKey: idempotencyKey,
        payload: jsonEncode(payload),
        createdAt: now,
        updatedAt: now,
        expiresAt: Value(expiresAt?.toUtc().toIso8601String()),
      ),
    );
    final row = await (_db.select(_db.outboxMutations)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .getSingle();
    return _map(row);
  }

  Future<List<OutboxEntry>> pending({String? userId}) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final query = _db.select(_db.outboxMutations)
      ..where((t) => t.synchronized.equals(0))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    if (userId != null) {
      query.where((t) => t.userId.equals(userId));
    }
    final rows = await query.get();
    return [
      for (final row in rows)
        if (row.expiresAt == null || row.expiresAt!.compareTo(now) > 0) _map(row),
    ];
  }

  Future<void> markSynced(String id) {
    return (_db.update(_db.outboxMutations)..where((t) => t.id.equals(id))).write(
      OutboxMutationsCompanion(
        synchronized: const Value(1),
        lastError: const Value(null),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  Future<void> markError(String id, String error) {
    return (_db.update(_db.outboxMutations)..where((t) => t.id.equals(id))).write(
      OutboxMutationsCompanion(
        lastError: Value(error),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  OutboxEntry _map(OutboxMutation row) {
    return OutboxEntry(
      id: row.id,
      feature: row.feature,
      operation: row.operation,
      idempotencyKey: row.idempotencyKey,
      payload: jsonDecode(row.payload) as Map<String, dynamic>,
      synchronized: row.synchronized == 1,
      userId: row.userId,
      lastError: row.lastError,
    );
  }
}
