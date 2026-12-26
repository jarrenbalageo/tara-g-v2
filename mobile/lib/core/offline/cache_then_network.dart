import 'dart:convert';

import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/app_database.dart';

class CachedValue {
  const CachedValue({
    required this.payload,
    required this.fromCache,
    this.fetchedAt,
  });

  final Map<String, dynamic> payload;
  final bool fromCache;
  final DateTime? fetchedAt;
}

class CacheThenNetwork {
  CacheThenNetwork(this._db);

  final AppDatabase _db;

  Future<Map<String, dynamic>?> readCache(String cacheKey) async {
    final row = await (_db.select(_db.cacheEntries)
          ..where((t) => t.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
    if (row == null) return null;
    return jsonDecode(row.payload) as Map<String, dynamic>;
  }

  Future<void> write(String cacheKey, Map<String, dynamic> payload) {
    return _db.into(_db.cacheEntries).insertOnConflictUpdate(
      CacheEntriesCompanion.insert(
        cacheKey: cacheKey,
        payload: jsonEncode(payload),
        fetchedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Stream<CachedValue> read(
    String cacheKey, {
    required Future<Map<String, dynamic>> Function() fetchRemote,
  }) async* {
    final cached = await (_db.select(_db.cacheEntries)
          ..where((t) => t.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
    if (cached != null) {
      yield CachedValue(
        payload: jsonDecode(cached.payload) as Map<String, dynamic>,
        fromCache: true,
        fetchedAt: DateTime.tryParse(cached.fetchedAt),
      );
    }

    try {
      final remote = await fetchRemote();
      await write(cacheKey, remote);
      yield CachedValue(
        payload: remote,
        fromCache: false,
        fetchedAt: DateTime.now().toUtc(),
      );
    } catch (error) {
      if (cached != null) return;
      if (error is Failure) rethrow;
      throw Failure(code: 'server_error', message: error.toString());
    }
  }
}
