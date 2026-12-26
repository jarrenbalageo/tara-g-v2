import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/offline/outbox_processor.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/core/storage/app_database.dart';

void main() {
  late AppDatabase db;
  late OutboxStore store;

  setUp(() {
    db = AppDatabase.memory();
    store = OutboxStore(db);
  });

  tearDown(() => db.close());

  test('mutation stays unsynced until remote accepts it', () async {
    await store.enqueue(
      feature: 'track_records',
      operation: 'manual_check_in',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'idem-1',
    );
    expect(await store.pending(), hasLength(1));

    var calls = 0;
    final processor = OutboxProcessor(
      store: store,
      send: (mutation) async {
        calls += 1;
        expect(mutation.idempotencyKey, 'idem-1');
      },
    );
    await processor.processPending();
    expect(calls, 1);
    expect(await store.pending(), isEmpty);
  });

  test('same idempotency key does not enqueue a second row', () async {
    await store.enqueue(
      feature: 'track_records',
      operation: 'manual_check_in',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'idem-1',
    );
    await store.enqueue(
      feature: 'track_records',
      operation: 'manual_check_in',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'idem-1',
    );
    expect(await store.pending(), hasLength(1));
  });

  test('replay after success does not call remote again', () async {
    await store.enqueue(
      feature: 'whats_next',
      operation: 'save',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'save-1',
    );
    var calls = 0;
    final processor = OutboxProcessor(
      store: store,
      send: (_) async {
        calls += 1;
      },
    );
    await processor.processPending();
    await processor.processPending();
    expect(calls, 1);
  });

  test('failed send keeps mutation unsynced with last error', () async {
    await store.enqueue(
      feature: 'track_records',
      operation: 'manual_check_in',
      payload: {'destination_id': 'd1'},
      idempotencyKey: 'idem-2',
    );
    final processor = OutboxProcessor(
      store: store,
      send: (_) async {
        throw Exception('offline');
      },
    );
    await processor.processPending();
    final pending = await store.pending();
    expect(pending, hasLength(1));
    expect(pending.single.lastError, contains('offline'));
  });
}
