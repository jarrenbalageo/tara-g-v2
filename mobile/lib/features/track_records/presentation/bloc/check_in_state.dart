import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';

enum CheckInStatus {
  initial,
  capturing,
  submitting,
  pendingUpload,
  verified,
  needsReview,
  rejected,
  manualSaved,
  permissionDenied,
  error,
}

class CheckInState {
  const CheckInState({
    required this.status,
    this.record,
    this.failure,
  });

  const CheckInState.initial() : status = CheckInStatus.initial, record = null, failure = null;

  final CheckInStatus status;
  final TrackRecord? record;
  final Failure? failure;

  bool get busy =>
      status == CheckInStatus.capturing || status == CheckInStatus.submitting;

  CheckInState copyWith({
    CheckInStatus? status,
    TrackRecord? record,
    bool clearRecord = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CheckInState(
      status: status ?? this.status,
      record: clearRecord ? null : (record ?? this.record),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}
