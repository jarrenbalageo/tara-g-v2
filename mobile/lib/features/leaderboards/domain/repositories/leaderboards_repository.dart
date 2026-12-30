import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';

abstract class LeaderboardsRepository {
  Future<LeaderboardSnapshot> getBoard({
    String period = 'current',
    String scope = 'global',
    String? region,
    String? cursor,
  });

  Future<MyLeaderboardRank> getMyRank({
    String period = 'current',
    String scope = 'global',
    String? region,
  });
}
