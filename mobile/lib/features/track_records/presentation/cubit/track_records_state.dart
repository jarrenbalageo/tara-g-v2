import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';

class TrackRecordsState {
  const TrackRecordsState({
    required this.loading,
    required this.records,
    this.stats,
    this.failure,
  });

  const TrackRecordsState.initial()
      : loading = false,
        records = const [],
        stats = null,
        failure = null;

  final bool loading;
  final List<TrackRecord> records;
  final TrackRecordStats? stats;
  final Failure? failure;

  bool get empty => !loading && records.isEmpty && failure == null;

  TrackRecordsState copyWith({
    bool? loading,
    List<TrackRecord>? records,
    TrackRecordStats? stats,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return TrackRecordsState(
      loading: loading ?? this.loading,
      records: records ?? this.records,
      stats: stats ?? this.stats,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}
