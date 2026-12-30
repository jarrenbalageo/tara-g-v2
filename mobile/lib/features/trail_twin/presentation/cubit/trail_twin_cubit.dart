import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/trail_twin/domain/entities/trail_twin.dart';
import 'package:tarag/features/trail_twin/domain/usecases/trail_twin_usecases.dart';

class TrailTwinState {
  const TrailTwinState({
    this.loading = true,
    this.busy = false,
    this.overview,
    this.shareLink,
    this.failure,
  });

  final bool loading;
  final bool busy;
  final TrailTwinOverview? overview;
  final RecapShareLink? shareLink;
  final Failure? failure;

  TrailTwinState copyWith({
    bool? loading,
    bool? busy,
    TrailTwinOverview? overview,
    RecapShareLink? shareLink,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return TrailTwinState(
      loading: loading ?? this.loading,
      busy: busy ?? this.busy,
      overview: overview ?? this.overview,
      shareLink: shareLink ?? this.shareLink,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

class TrailTwinCubit extends Cubit<TrailTwinState> {
  TrailTwinCubit({
    required this._load,
    required this._updatePrivacy,
    required this._share,
  }) : super(const TrailTwinState());

  final LoadTrailTwin _load;
  final UpdateTrailTwinPrivacy _updatePrivacy;
  final ShareQuarterlyRecap _share;

  Future<void> load([String period = 'latest']) async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final overview = await _load(period);
      if (isClosed) return;
      emit(state.copyWith(loading: false, overview: overview));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<void> setPrivacy({bool? trailTwinOptIn, bool? publicRecaps}) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      final privacy = await _updatePrivacy(
        trailTwinOptIn: trailTwinOptIn,
        publicRecaps: publicRecaps,
      );
      if (isClosed) return;
      final updated = state.overview?.copyWith(privacy: privacy);
      emit(state.copyWith(overview: updated));
      // Opting in or out changes the match, so refetch it and refresh the cache.
      final fresh = updated == null ? null : await _load(updated.period);
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          overview: fresh == null || fresh.fromCache ? updated : fresh,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, failure: failure));
    }
  }

  Future<(RecapShareLink?, Failure?)> share(String period) async {
    if (state.busy) return (null, null);
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      final link = await _share(period);
      if (isClosed) return (link, null);
      emit(state.copyWith(busy: false, shareLink: link));
      return (link, null);
    } on Failure catch (failure) {
      if (isClosed) return (null, failure);
      emit(state.copyWith(busy: false));
      return (null, failure);
    }
  }
}
