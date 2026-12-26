import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/storage/app_database.dart';

void main() {
  late AppDatabase db;
  late GpsQueue queue;

  setUp(() {
    db = AppDatabase.memory();
    queue = GpsQueue(db);
  });

  tearDown(() => db.close());

  GpsCapture capture({
    required String key,
    DateTime? createdAt,
  }) {
    final now = createdAt ?? DateTime.utc(2026, 12, 26, 2);
    return GpsCapture(
      idempotencyKey: key,
      destinationId: 'd1',
      latitude: 16.7,
      longitude: 120.7,
      accuracyM: 12,
      gpsFixAt: now,
      deviceAt: now.add(const Duration(minutes: 1)),
      isMock: false,
      deviceCompromised: false,
      fixCount: 2,
      dwellSeconds: 130,
      createdAt: now,
    );
  }

  test('queued evidence stays pending upload and is never verified locally', () async {
    await queue.enqueue(capture(key: 'gps-1'));
    final pending = await queue.pending(now: DateTime.utc(2026, 12, 26, 3));
    expect(pending, hasLength(1));
    expect(pending.single.uploadState, 'pending_upload');
    expect(pending.single.uploadState, isNot('verified'));
  });

  test('expired evidence is dropped and not returned for upload', () async {
    await queue.enqueue(
      capture(key: 'gps-old', createdAt: DateTime.utc(2026, 12, 18)),
    );
    await queue.enqueue(
      capture(key: 'gps-new', createdAt: DateTime.utc(2026, 12, 25)),
    );
    final pending = await queue.pending(now: DateTime.utc(2026, 12, 26));
    expect(pending.map((e) => e.idempotencyKey), ['gps-new']);
    final leftover = await db.select(db.queuedGpsEvidence).get();
    expect(leftover.map((e) => e.idempotencyKey), ['gps-new']);
  });

  test('same idempotency key does not enqueue twice', () async {
    await queue.enqueue(capture(key: 'gps-1'));
    await queue.enqueue(capture(key: 'gps-1'));
    final pending = await queue.pending(now: DateTime.utc(2026, 12, 26, 3));
    expect(pending, hasLength(1));
  });
}
