import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/domain/repositories/track_records_repository.dart';
import 'package:tarag/features/track_records/domain/services/location_service.dart';
import 'package:tarag/features/track_records/domain/usecases/track_record_usecases.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_bloc.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService({this.permission = true, this.reading});

  bool permission;
  GpsReading? reading;

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<GpsReading?> capture() async => reading;
}

class _FakeRepository implements TrackRecordsRepository {
  TrackRecord? manualResult;
  TrackRecord? gpsResult;
  Failure? failure;

  @override
  Future<TrackRecord> logManual({
    required String destinationId,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) async {
    if (failure != null) throw failure!;
    return manualResult!;
  }

  @override
  Future<TrackRecord> submitGps({
    required String destinationId,
    required GpsReading reading,
    required String idempotencyKey,
    required DateTime loggedAt,
  }) async {
    if (failure != null) throw failure!;
    return gpsResult!;
  }

  @override
  Future<List<TrackRecord>> listRecords() async => const [];

  @override
  Future<TrackRecordStats> stats() async => const TrackRecordStats(
    verifiedCount: 0,
    manualCount: 0,
    currentMonthPoints: 0,
    totalPoints: 0,
  );
}

TrackRecord _record({
  String method = 'gps',
  String status = 'verified',
  int points = 200,
  String uploadState = 'synced',
  String? rejectionCode,
}) {
  return TrackRecord(
    id: 'srv-1',
    idempotencyKey: 'key-1',
    destinationId: 'dest-1',
    method: method,
    verificationStatus: status,
    loggedAt: DateTime.utc(2026, 12, 30, 9),
    awardedPoints: points,
    rejectionCode: rejectionCode,
    uploadState: uploadState,
  );
}

GpsReading _reading() {
  final fix = DateTime.utc(2026, 12, 30, 9);
  return GpsReading(
    latitude: 16.596,
    longitude: 120.899,
    accuracyM: 20,
    gpsFixAt: fix,
    deviceAt: fix,
    fixCount: 2,
    dwellSeconds: 120,
  );
}

CheckInBloc _bloc(_FakeRepository repo, _FakeLocationService location) {
  return CheckInBloc(
    locationService: location,
    logManualVisit: LogManualVisit(repo),
    submitGpsCheckIn: SubmitGpsCheckIn(repo),
  );
}

void main() {
  test('GPS without permission emits permissionDenied', () async {
    final bloc = _bloc(_FakeRepository(), _FakeLocationService(permission: false));
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([
        CheckInStatus.capturing,
        CheckInStatus.permissionDenied,
      ]),
    );
    bloc.add(const CheckInGpsRequested('dest-1'));
    await expectation;
  });

  test('GPS capture returning null emits error', () async {
    final bloc = _bloc(_FakeRepository(), _FakeLocationService());
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([CheckInStatus.capturing, CheckInStatus.error]),
    );
    bloc.add(const CheckInGpsRequested('dest-1'));
    await expectation;
  });

  test('GPS verified record emits verified with points', () async {
    final repo = _FakeRepository()..gpsResult = _record();
    final bloc = _bloc(repo, _FakeLocationService(reading: _reading()));
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([
        CheckInStatus.capturing,
        CheckInStatus.submitting,
        CheckInStatus.verified,
      ]),
    );
    bloc.add(const CheckInGpsRequested('dest-1'));
    await expectation;
    expect(bloc.state.record?.awardedPoints, 200);
  });

  test('GPS pending record emits pendingUpload', () async {
    final repo = _FakeRepository()
      ..gpsResult = _record(status: 'pending', points: 0, uploadState: 'pending_upload');
    final bloc = _bloc(repo, _FakeLocationService(reading: _reading()));
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([
        CheckInStatus.capturing,
        CheckInStatus.submitting,
        CheckInStatus.pendingUpload,
      ]),
    );
    bloc.add(const CheckInGpsRequested('dest-1'));
    await expectation;
  });

  test('GPS rejected record emits rejected', () async {
    final repo = _FakeRepository()
      ..gpsResult = _record(
        status: 'rejected',
        points: 0,
        rejectionCode: 'outside_radius',
      );
    final bloc = _bloc(repo, _FakeLocationService(reading: _reading()));
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([
        CheckInStatus.capturing,
        CheckInStatus.submitting,
        CheckInStatus.rejected,
      ]),
    );
    bloc.add(const CheckInGpsRequested('dest-1'));
    await expectation;
  });

  test('manual saved and pending records map to their states', () async {
    final repo = _FakeRepository()
      ..manualResult = _record(method: 'manual', status: 'not_required', points: 0);
    final bloc = _bloc(repo, _FakeLocationService());
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([CheckInStatus.submitting, CheckInStatus.manualSaved]),
    );
    bloc.add(const CheckInManualRequested('dest-1'));
    await expectation;

    repo.manualResult = _record(
      method: 'manual',
      status: 'not_required',
      points: 0,
      uploadState: 'pending_upload',
    );
    final pendingExpectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([CheckInStatus.submitting, CheckInStatus.pendingUpload]),
    );
    bloc.add(const CheckInManualRequested('dest-1'));
    await pendingExpectation;
  });

  test('repository failure emits error state', () async {
    final repo = _FakeRepository()
      ..failure = const Failure(code: 'server_error', message: 'boom');
    final bloc = _bloc(repo, _FakeLocationService());
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([CheckInStatus.submitting, CheckInStatus.error]),
    );
    bloc.add(const CheckInManualRequested('dest-1'));
    await expectation;
    expect(bloc.state.failure?.message, 'boom');
  });
}
