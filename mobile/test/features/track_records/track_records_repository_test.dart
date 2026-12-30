import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/outbox_processor.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_local_data_source.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_remote_data_source.dart';
import 'package:tarag/features/track_records/data/repositories/track_records_repository_impl.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';

class _FakeConnectivity implements ConnectivityMonitor {
  bool online = true;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onOnline => const Stream.empty();
}

http.Response _json(Object body, [int status = 200]) {
  return http.Response(jsonEncode(body), status);
}

class _Harness {
  _Harness() {
    final db = AppDatabase.memory();
    final outbox = OutboxStore(db);
    final gpsQueue = GpsQueue(db);
    final local = TrackRecordsLocalDataSource(db);
    final connectivity = _FakeConnectivity();
    final client = MockClient((request) async {
      if (!connectivity.online) {
        throw http.ClientException('offline');
      }
      final body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path == '/api/v1/check-ins/manual') {
        return _json({
          'data': {
            'id': 'srv-manual-1',
            'destination_id': body['destination_id'],
            'method': 'manual',
            'verification_status': 'not_required',
            'logged_at': body['logged_at'],
            'awarded_points': 0,
          },
        }, 201);
      }
      if (request.url.path == '/api/v1/check-ins/gps') {
        return _json({
          'data': {
            'id': 'srv-gps-1',
            'destination_id': body['destination_id'],
            'method': 'gps',
            'verification_status': 'verified',
            'logged_at': body['logged_at'],
            'distance_m': 12.5,
            'awarded_points': 200,
          },
        }, 201);
      }
      if (request.url.path == '/api/v1/me/check-ins') {
        return _json({'data': <dynamic>[]});
      }
      if (request.url.path == '/api/v1/me/stats') {
        return _json({
          'data': {
            'verified_count': 1,
            'manual_count': 1,
            'current_month_points': 200,
            'total_points': 200,
          },
        });
      }
      return http.Response('{}', 404);
    });
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: client,
      readToken: () async => 'tok',
    );
    impl = TrackRecordsRepositoryImpl(
      remote: TrackRecordsRemoteDataSource(api),
      local: local,
      outbox: outbox,
      gpsQueue: gpsQueue,
      connectivity: connectivity,
      currentUserId: () async => currentUser,
    );
    this.db = db;
    this.outbox = outbox;
    this.gpsQueue = gpsQueue;
    this.local = local;
    this.connectivity = connectivity;
  }

  String? currentUser = 'user-a';

  late final TrackRecordsRepositoryImpl impl;
  late final AppDatabase db;
  late final OutboxStore outbox;
  late final GpsQueue gpsQueue;
  late final TrackRecordsLocalDataSource local;
  late final _FakeConnectivity connectivity;

  Future<void> dispose() => db.close();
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('manual visit online syncs and clears outbox', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    final record = await h.impl.logManual(
      destinationId: 'dest-1',
      idempotencyKey: 'key-manual-1',
      loggedAt: DateTime.utc(2026, 12, 30, 8),
    );

    expect(record.uploadState, 'synced');
    expect(record.id, 'srv-manual-1');
    expect(await h.outbox.pending(), isEmpty);
    final cached = await h.local.listAll();
    expect(cached, hasLength(1));
    expect(cached.first.isPending, isFalse);
  });

  test('manual visit offline stays pending then syncs via outbox', () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.connectivity.online = false;

    final record = await h.impl.logManual(
      destinationId: 'dest-1',
      idempotencyKey: 'key-manual-2',
      loggedAt: DateTime.utc(2026, 12, 30, 8),
    );

    expect(record.uploadState, 'pending_upload');
    expect(record.verificationStatus, 'not_required');
    expect(await h.outbox.pending(), hasLength(1));

    h.connectivity.online = true;
    final processor = OutboxProcessor(
      store: h.outbox,
      send: h.impl.syncManualEntry,
    );
    await processor.processPending();

    expect(await h.outbox.pending(), isEmpty);
    final cached = await h.local.listAll();
    expect(cached, hasLength(1));
    expect(cached.first.uploadState, 'synced');
    expect(cached.first.id, 'srv-manual-1');
  });

  test('GPS check-in offline queues evidence then uploads on reconnect', () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.connectivity.online = false;

    final record = await h.impl.submitGps(
      destinationId: 'dest-1',
      reading: _reading(),
      idempotencyKey: 'key-gps-1',
      loggedAt: DateTime.utc(2026, 12, 30, 9),
    );

    expect(record.uploadState, 'pending_upload');
    expect(record.verificationStatus, 'pending');
    expect(await h.gpsQueue.pending(now: DateTime.utc(2026, 12, 30, 10)), hasLength(1));

    h.connectivity.online = true;
    final coordinator = SyncCoordinator(
      connectivity: h.connectivity,
      outbox: OutboxProcessor(
        store: h.outbox,
        send: (_) async => throw const Failure(
          code: 'server_error',
          message: 'unused',
        ),
      ),
      gpsQueue: h.gpsQueue,
      uploadGps: h.impl.uploadGpsCapture,
      now: () => DateTime.utc(2026, 12, 30, 10),
    );
    await coordinator.refresh();

    expect(await h.gpsQueue.pending(now: DateTime.utc(2026, 12, 30, 10)), isEmpty);
    final cached = await h.local.listAll();
    expect(cached, hasLength(1));
    expect(cached.first.uploadState, 'synced');
    expect(cached.first.verificationStatus, 'verified');
    expect(cached.first.awardedPoints, 200);
  });

  test('listRecords serves pending cache while offline', () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.connectivity.online = false;

    await h.impl.logManual(
      destinationId: 'dest-1',
      idempotencyKey: 'key-manual-3',
      loggedAt: DateTime.utc(2026, 12, 30, 8),
    );

    final records = await h.impl.listRecords();
    expect(records, hasLength(1));
    expect(records.first.isPending, isTrue);
  });

  test('stats fall back to cache while offline', () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.connectivity.online = false;

    await h.impl.submitGps(
      destinationId: 'dest-1',
      reading: _reading(),
      idempotencyKey: 'key-gps-2',
      loggedAt: DateTime.utc(2026, 12, 30, 9),
    );

    final stats = await h.impl.stats();
    expect(stats.verifiedCount, 0);
    expect(stats.manualCount, 0);
    expect(stats.totalPoints, 0);
  });

  test('queued check-ins are isolated per user across sign-out', () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.connectivity.online = false;
    h.currentUser = 'user-a';

    await h.impl.logManual(
      destinationId: 'dest-1',
      idempotencyKey: 'key-user-a-manual',
      loggedAt: DateTime.utc(2026, 12, 30, 8),
    );
    await h.impl.submitGps(
      destinationId: 'dest-1',
      reading: _reading(),
      idempotencyKey: 'key-user-a-gps',
      loggedAt: DateTime.utc(2026, 12, 30, 9),
    );

    // User A signs out and User B signs in while online.
    await h.local.clearSynced();
    h.currentUser = 'user-b';
    h.connectivity.online = true;

    final processor = OutboxProcessor(
      store: h.outbox,
      currentUserId: () async => h.currentUser,
      send: (entry) => h.impl.syncManualEntry(entry),
    );
    final coordinator = SyncCoordinator(
      connectivity: h.connectivity,
      outbox: processor,
      gpsQueue: h.gpsQueue,
      currentUserId: () async => h.currentUser,
      uploadGps: (capture) => h.impl.uploadGpsCapture(capture),
      now: () => DateTime.utc(2026, 12, 30, 10),
    );

    await coordinator.refresh();
    expect(await h.impl.listRecords(), isEmpty);
    expect(await h.outbox.pending(userId: 'user-a'), hasLength(1));
    expect(await h.gpsQueue.pending(now: DateTime.utc(2026, 12, 30, 10), userId: 'user-a'), hasLength(1));

    // User A signs back in and their queued check-ins upload.
    h.currentUser = 'user-a';
    await coordinator.refresh();
    expect(await h.outbox.pending(userId: 'user-a'), isEmpty);
    expect(await h.gpsQueue.pending(now: DateTime.utc(2026, 12, 30, 10), userId: 'user-a'), isEmpty);
    final records = await h.local.listAll(userId: 'user-a');
    expect(records, hasLength(2));
    expect(records.every((r) => !r.isPending), isTrue);
  });
}
