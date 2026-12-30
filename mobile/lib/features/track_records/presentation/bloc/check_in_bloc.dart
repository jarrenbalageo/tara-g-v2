import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/domain/services/location_service.dart';
import 'package:tarag/features/track_records/domain/usecases/track_record_usecases.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_event.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_state.dart';

export 'check_in_event.dart';
export 'check_in_state.dart';

class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  CheckInBloc({
    required this._locationService,
    required this._logManualVisit,
    required this._submitGpsCheckIn,
  }) : super(const CheckInState.initial()) {
    on<CheckInManualRequested>(_onManual);
    on<CheckInGpsRequested>(_onGps);
  }

  final LocationService _locationService;
  final LogManualVisit _logManualVisit;
  final SubmitGpsCheckIn _submitGpsCheckIn;

  Future<void> _onManual(
    CheckInManualRequested event,
    Emitter<CheckInState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CheckInStatus.submitting,
        clearRecord: true,
        clearFailure: true,
      ),
    );
    try {
      final record = await _logManualVisit(
        destinationId: event.destinationId,
        idempotencyKey: _newIdempotencyKey(),
        loggedAt: DateTime.now().toUtc(),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: _statusFor(record),
          record: record,
          clearFailure: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: CheckInStatus.error, failure: failure));
    }
  }

  Future<void> _onGps(
    CheckInGpsRequested event,
    Emitter<CheckInState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CheckInStatus.capturing,
        clearRecord: true,
        clearFailure: true,
      ),
    );
    try {
      if (!await _locationService.hasPermission()) {
        if (isClosed) return;
        emit(state.copyWith(status: CheckInStatus.permissionDenied));
        return;
      }
      final reading = await _locationService.capture();
      if (reading == null) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: CheckInStatus.error,
            failure: const Failure(
              code: 'server_error',
              message: 'Location unavailable.',
            ),
          ),
        );
        return;
      }
      if (isClosed) return;
      emit(state.copyWith(status: CheckInStatus.submitting));
      final record = await _submitGpsCheckIn(
        destinationId: event.destinationId,
        reading: reading,
        idempotencyKey: _newIdempotencyKey(),
        loggedAt: reading.gpsFixAt,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: _statusFor(record),
          record: record,
          clearFailure: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: CheckInStatus.error, failure: failure));
    }
  }

  CheckInStatus _statusFor(TrackRecord record) {
    if (record.isPending) return CheckInStatus.pendingUpload;
    return switch (record.verificationStatus) {
      'verified' => CheckInStatus.verified,
      'needs_review' => CheckInStatus.needsReview,
      'rejected' => CheckInStatus.rejected,
      _ => record.method == 'manual'
          ? CheckInStatus.manualSaved
          : CheckInStatus.verified,
    };
  }
}

String _newIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
      '${hex.substring(20, 32)}';
}
