import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/track_records/domain/usecases/track_record_usecases.dart';
import 'package:tarag/features/track_records/presentation/cubit/track_records_state.dart';

export 'track_records_state.dart';

class TrackRecordsCubit extends Cubit<TrackRecordsState> {
  TrackRecordsCubit({
    required this._listTrackRecords,
    required this._getTrackRecordStats,
  }) : super(const TrackRecordsState.initial());

  final ListTrackRecords _listTrackRecords;
  final GetTrackRecordStats _getTrackRecordStats;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final records = await _listTrackRecords();
      if (isClosed) return;
      emit(state.copyWith(loading: true, records: records));
      final stats = await _getTrackRecordStats();
      if (isClosed) return;
      emit(state.copyWith(loading: false, records: records, stats: stats));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }
}
