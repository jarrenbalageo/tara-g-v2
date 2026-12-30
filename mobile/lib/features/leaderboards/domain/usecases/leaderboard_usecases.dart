import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';
import 'package:tarag/features/leaderboards/domain/repositories/leaderboards_repository.dart';

class GetLeaderboard {
  const GetLeaderboard(this._repository);

  final LeaderboardsRepository _repository;

  Future<LeaderboardSnapshot> call({
    String period = 'current',
    String scope = 'global',
    String? region,
    String? cursor,
  }) => _repository.getBoard(
    period: period,
    scope: scope,
    region: region,
    cursor: cursor,
  );
}

class GetMyLeaderboardRank {
  const GetMyLeaderboardRank(this._repository);

  final LeaderboardsRepository _repository;

  Future<MyLeaderboardRank> call({
    String period = 'current',
    String scope = 'global',
    String? region,
  }) => _repository.getMyRank(period: period, scope: scope, region: region);
}
