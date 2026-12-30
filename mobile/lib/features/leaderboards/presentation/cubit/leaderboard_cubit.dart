import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';
import 'package:tarag/features/leaderboards/domain/usecases/leaderboard_usecases.dart';

class LeaderboardState {
  const LeaderboardState({
    this.period = 'current',
    this.scope = 'global',
    this.region = 'CAR',
    this.loading = false,
    this.entries = const [],
    this.myRank,
    this.generatedAt,
    this.nextCursor,
    this.fromCache = false,
    this.failure,
  });

  final String period;
  final String scope;
  final String region;
  final bool loading;
  final List<LeaderboardEntry> entries;
  final MyLeaderboardRank? myRank;
  final DateTime? generatedAt;
  final String? nextCursor;
  final bool fromCache;
  final Failure? failure;

  bool get empty => !loading && failure == null && entries.isEmpty;

  LeaderboardState copyWith({
    String? period,
    String? scope,
    String? region,
    bool? loading,
    List<LeaderboardEntry>? entries,
    MyLeaderboardRank? myRank,
    DateTime? generatedAt,
    String? nextCursor,
    bool? fromCache,
    Failure? failure,
    bool clearFailure = false,
    bool clearCursor = false,
  }) {
    return LeaderboardState(
      period: period ?? this.period,
      scope: scope ?? this.scope,
      region: region ?? this.region,
      loading: loading ?? this.loading,
      entries: entries ?? this.entries,
      myRank: myRank ?? this.myRank,
      generatedAt: generatedAt ?? this.generatedAt,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      fromCache: fromCache ?? this.fromCache,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

class LeaderboardCubit extends Cubit<LeaderboardState> {
  LeaderboardCubit({
    required this._getLeaderboard,
    required this._getMyLeaderboardRank,
  }) : super(const LeaderboardState());

  final GetLeaderboard _getLeaderboard;
  final GetMyLeaderboardRank _getMyLeaderboardRank;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    final region = state.scope == 'region' ? state.region : null;
    try {
      final board = await _getLeaderboard(
        period: state.period,
        scope: state.scope,
        region: region,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          entries: board.entries,
          generatedAt: board.generatedAt,
          nextCursor: board.nextCursor,
          clearCursor: board.nextCursor == null,
          fromCache: board.fromCache,
          clearFailure: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
      return;
    }

    try {
      final myRank = await _getMyLeaderboardRank(
        period: state.period,
        scope: state.scope,
        region: region,
      );
      if (isClosed) return;
      emit(state.copyWith(myRank: myRank));
    } on Failure {
      // Board already loaded; keep existing myRank if /me fails.
    }
  }

  Future<void> setScope(String scope) async {
    if (state.scope == scope) return;
    emit(state.copyWith(scope: scope, entries: const [], clearCursor: true));
    await load();
  }

  Future<void> setRegion(String region) async {
    if (state.region == region && state.scope == 'region') return;
    emit(
      state.copyWith(
        scope: 'region',
        region: region,
        entries: const [],
        clearCursor: true,
      ),
    );
    await load();
  }
}
