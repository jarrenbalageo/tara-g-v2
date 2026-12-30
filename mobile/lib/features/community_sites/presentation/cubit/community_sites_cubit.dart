import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/domain/usecases/community_site_usecases.dart';

class CommunitySitesState {
  const CommunitySitesState({
    this.loading = true,
    this.submissions = const [],
    this.nearby = const [],
    this.busy = false,
    this.failure,
  });

  final bool loading;
  final List<CommunitySubmission> submissions;
  final List<NearbyCandidate> nearby;
  final bool busy;
  final Failure? failure;

  CommunitySitesState copyWith({
    bool? loading,
    List<CommunitySubmission>? submissions,
    List<NearbyCandidate>? nearby,
    bool? busy,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CommunitySitesState(
      loading: loading ?? this.loading,
      submissions: submissions ?? this.submissions,
      nearby: nearby ?? this.nearby,
      busy: busy ?? this.busy,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

class CommunitySitesCubit extends Cubit<CommunitySitesState> {
  CommunitySitesCubit({
    required this._listMine,
    required this._checkNearby,
    required this._submit,
    required this._withdraw,
    required this._draft,
  }) : super(const CommunitySitesState());

  final ListMySubmissions _listMine;
  final CheckNearbySites _checkNearby;
  final SubmitCommunitySite _submit;
  final WithdrawCommunitySubmission _withdraw;
  final ManageSubmissionDraft _draft;
  int _nearbyRequest = 0;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final items = await _listMine();
      if (isClosed) return;
      emit(state.copyWith(loading: false, submissions: items));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<void> checkNearby({
    required double latitude,
    required double longitude,
    required String category,
  }) async {
    final request = ++_nearbyRequest;
    try {
      final items = await _checkNearby(
        latitude: latitude,
        longitude: longitude,
        category: category,
      );
      if (isClosed || request != _nearbyRequest) return;
      emit(state.copyWith(nearby: items));
    } on Failure {
      if (isClosed || request != _nearbyRequest) return;
      emit(state.copyWith(nearby: const []));
    }
  }

  void clearNearby() {
    _nearbyRequest++;
    if (state.nearby.isNotEmpty) emit(state.copyWith(nearby: const []));
  }

  Future<(CommunitySubmission?, Failure?)> submit(SubmissionDraft draft) async {
    if (state.busy) return (null, null);
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      final created = await _submit(draft);
      if (isClosed) return (created, null);
      emit(
        state.copyWith(
          busy: false,
          submissions: [created, ...state.submissions],
        ),
      );
      return (created, null);
    } on Failure catch (failure) {
      if (isClosed) return (null, failure);
      emit(state.copyWith(busy: false, failure: failure));
      return (null, failure);
    }
  }

  Future<void> withdraw(String id) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      final updated = await _withdraw(id);
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          submissions: [
            for (final item in state.submissions)
              if (item.id == id) updated else item,
          ],
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, failure: failure));
    }
  }

  Future<SubmissionDraft?> readDraft() => _draft.read();

  Future<void> saveDraft(SubmissionDraft draft) => _draft.save(draft);
}
