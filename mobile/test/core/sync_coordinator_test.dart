import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/online_only.dart';
import 'package:tarag/core/offline/outbox_processor.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/storage/app_database.dart';

class FakeConnectivity implements ConnectivityMonitor {
  FakeConnectivity({this.online = true});

  bool online;
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onOnline => _controller.stream;

  void setOnline(bool value) {
    online = value;
    _controller.add(value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late OutboxStore store;
  late GpsQueue gps;
  late FakeConnectivity connectivity;

  setUp(() {
    db = AppDatabase.memory();
    store = OutboxStore(db);
    gps = GpsQueue(db);
    connectivity = FakeConnectivity();
  });

  tearDown(() async {
    await db.close();
  });

  test('online-only helper fails closed when offline', () async {
    connectivity.online = false;
    expect(
      () => onlineOnly(
        connectivity: connectivity,
        call: () async => 'ok',
      ),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'offline')),
    );
  });

  test('refresh uploads pending outbox and gps then drops expired gps', () async {
    await store.enqueue(
      feature: 'track_records',
      operation: 'manual_check_in',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'm1',
    );
    await gps.enqueue(
      GpsCapture(
        idempotencyKey: 'g-old',
        destinationId: 'd1',
        latitude: 1,
        longitude: 2,
        accuracyM: 10,
        gpsFixAt: DateTime.utc(2026, 12, 18),
        deviceAt: DateTime.utc(2026, 12, 18),
        isMock: false,
        deviceCompromised: false,
        fixCount: 2,
        dwellSeconds: 120,
        createdAt: DateTime.utc(2026, 12, 18),
      ),
    );
    await gps.enqueue(
      GpsCapture(
        idempotencyKey: 'g-new',
        destinationId: 'd1',
        latitude: 1,
        longitude: 2,
        accuracyM: 10,
        gpsFixAt: DateTime.utc(2026, 12, 25),
        deviceAt: DateTime.utc(2026, 12, 25),
        isMock: false,
        deviceCompromised: false,
        fixCount: 2,
        dwellSeconds: 120,
        createdAt: DateTime.utc(2026, 12, 25),
      ),
    );

    final uploadedGps = <String>[];
    final coordinator = SyncCoordinator(
      connectivity: connectivity,
      outbox: OutboxProcessor(store: store, send: (_) async {}),
      gpsQueue: gps,
      uploadGps: (capture) async {
        uploadedGps.add(capture.idempotencyKey);
      },
      now: () => DateTime.utc(2026, 12, 26),
    );

    await coordinator.refresh();
    expect(await store.pending(), isEmpty);
    expect(uploadedGps, ['g-new']);
    expect(await gps.pending(now: DateTime.utc(2026, 12, 26)), isEmpty);
  });

  test('connectivity restore triggers sync', () async {
    connectivity.online = false;
    await store.enqueue(
      feature: 'whats_next',
      operation: 'save',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 's1',
    );
    var calls = 0;
    final coordinator = SyncCoordinator(
      connectivity: connectivity,
      outbox: OutboxProcessor(
        store: store,
        send: (_) async {
          calls += 1;
        },
      ),
      gpsQueue: gps,
    );
    await coordinator.start();
    connectivity.setOnline(true);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    await coordinator.stop();
  });

  test('app resume triggers sync', () async {
    await store.enqueue(
      feature: 'whats_next',
      operation: 'save',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 's2',
    );
    var calls = 0;
    final coordinator = SyncCoordinator(
      connectivity: connectivity,
      outbox: OutboxProcessor(
        store: store,
        send: (_) async {
          calls += 1;
        },
      ),
      gpsQueue: gps,
    );
    await coordinator.start();
    coordinator.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    await coordinator.stop();
  });
}
