import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';

class LeaderboardsLocalDataSource {
  LeaderboardsLocalDataSource(this._db);

  final AppDatabase _db;

  String _boardKey(String period, String scope, String? region) =>
      'leaderboard:board:$period:$scope:${region ?? '*'}';

  String _meKey(String period, String scope, String? region) =>
      'leaderboard:me:$period:$scope:${region ?? '*'}';

  Future<void> saveBoard(
    String period,
    String scope,
    String? region,
    LeaderboardSnapshot snapshot,
  ) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: _boardKey(period, scope, region),
            payload: jsonEncode(snapshot.toJson()),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<LeaderboardSnapshot?> readBoard(
    String period,
    String scope,
    String? region,
  ) async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_boardKey(period, scope, region))))
        .getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    if (decoded is! Map) return null;
    return LeaderboardSnapshot.fromJson(
      Map<String, dynamic>.from(decoded),
      fromCache: true,
    );
  }

  Future<void> saveMyRank(
    String period,
    String scope,
    String? region,
    MyLeaderboardRank rank,
  ) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: _meKey(period, scope, region),
            payload: jsonEncode(rank.toJson()),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<MyLeaderboardRank?> readMyRank(
    String period,
    String scope,
    String? region,
  ) async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_meKey(period, scope, region))))
        .getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    if (decoded is! Map) return null;
    return MyLeaderboardRank.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> clearMyRanks() async {
    await (_db.delete(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.like('leaderboard:me:%'))).go();
  }
}
