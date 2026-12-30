import 'package:tarag/features/track_records/domain/entities/track_record.dart';

abstract class TrackRecordsRepository {
  Future<TrackRecord> logManual({
    required String destinationId,
    required String idempotencyKey,
    required DateTime loggedAt,
  });

  Future<TrackRecord> submitGps({
    required String destinationId,
    required GpsReading reading,
    required String idempotencyKey,
    required DateTime loggedAt,
  });

  Future<List<TrackRecord>> listRecords();

  Future<TrackRecordStats> stats();
}
