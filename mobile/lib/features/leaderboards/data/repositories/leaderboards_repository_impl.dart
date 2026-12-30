import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/leaderboards/data/datasources/leaderboards_local_data_source.dart';
import 'package:tarag/features/leaderboards/data/datasources/leaderboards_remote_data_source.dart';
import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';
import 'package:tarag/features/leaderboards/domain/repositories/leaderboards_repository.dart';

class LeaderboardsRepositoryImpl implements LeaderboardsRepository {
  LeaderboardsRepositoryImpl({required this.remote, required this.local});

  final LeaderboardsRemoteDataSource remote;
  final LeaderboardsLocalDataSource local;

  @override
  Future<LeaderboardSnapshot> getBoard({
    String period = 'current',
    String scope = 'global',
    String? region,
    String? cursor,
  }) async {
    try {
      final json = await remote.getBoard(
        period: period,
        scope: scope,
        region: region,
        cursor: cursor,
      );
      final snapshot = LeaderboardSnapshot.fromJson(json);
      if (cursor == null || cursor.isEmpty) {
        await local.saveBoard(period, scope, region, snapshot);
      }
      return snapshot;
    } on Failure catch (failure) {
      if ((cursor == null || cursor.isEmpty) && _canFallback(failure)) {
        final cached = await local.readBoard(period, scope, region);
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  @override
  Future<MyLeaderboardRank> getMyRank({
    String period = 'current',
    String scope = 'global',
    String? region,
  }) async {
    try {
      final json = await remote.getMyRank(
        period: period,
        scope: scope,
        region: region,
      );
      final data = json['data'];
      if (data is! Map) {
        throw const Failure(
          code: 'server_error',
          message: 'Could not load your rank',
        );
      }
      final rank = MyLeaderboardRank.fromJson(Map<String, dynamic>.from(data));
      await local.saveMyRank(period, scope, region, rank);
      return rank;
    } on Failure catch (failure) {
      if (_canFallback(failure)) {
        final cached = await local.readMyRank(period, scope, region);
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  bool _canFallback(Failure failure) =>
      failure.code == 'offline' || failure.code == 'timeout';
}
