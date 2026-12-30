import 'dart:convert';

import 'package:tarag/core/storage/app_database.dart';

class TrailTwinLocalDataSource {
  TrailTwinLocalDataSource(this._db);

  static const _cacheKey = 'trail_twin:latest';
  final AppDatabase _db;

  Future<Map<String, dynamic>?> readCached() async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_cacheKey))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  Future<void> saveCached(Map<String, dynamic> payload) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: _cacheKey,
            payload: jsonEncode(payload),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<void> clearUserData() async {
    await (_db.delete(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_cacheKey))).go();
  }
}
