import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/domain/repositories/track_records_repository.dart';

class LogManualVisit {
  LogManualVisit(this._repository);

  final TrackRecordsRepository _repository;

  Future<TrackRecord> call({
    required String destinationId,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) {
    return _repository.logManual(
      destinationId: destinationId,
      idempotencyKey: idempotencyKey,
      loggedAt: loggedAt,
    );
  }
}

class SubmitGpsCheckIn {
  SubmitGpsCheckIn(this._repository);

  final TrackRecordsRepository _repository;

  Future<TrackRecord> call({
    required String destinationId,
    required GpsReading reading,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) {
    return _repository.submitGps(
      destinationId: destinationId,
      reading: reading,
      idempotencyKey: idempotencyKey,
      loggedAt: loggedAt,
    );
  }
}

class ListTrackRecords {
  ListTrackRecords(this._repository);

  final TrackRecordsRepository _repository;

  Future<List<TrackRecord>> call() => _repository.listRecords();
}

class GetTrackRecordStats {
  GetTrackRecordStats(this._repository);

  final TrackRecordsRepository _repository;

  Future<TrackRecordStats> call() => _repository.stats();
}
