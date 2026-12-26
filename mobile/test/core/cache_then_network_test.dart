import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/offline/cache_then_network.dart';
import 'package:tarag/core/storage/app_database.dart';

void main() {
  late AppDatabase db;
  late CacheThenNetwork cache;

  setUp(() {
    db = AppDatabase.memory();
    cache = CacheThenNetwork(db);
  });

  tearDown(() => db.close());

  test('emits cached payload when network is down', () async {
    await cache.write('catalog', {'data': ['peak']});
    final values = await cache
        .read(
          'catalog',
          fetchRemote: () async {
            throw const Failure(code: 'offline', message: 'No network connection');
          },
        )
        .toList();
    expect(values, hasLength(1));
    expect(values.single.fromCache, isTrue);
    expect(values.single.payload['data'], ['peak']);
  });

  test('missing cache plus network failure throws typed failure', () async {
    expect(
      cache
          .read(
            'catalog',
            fetchRemote: () async {
              throw const Failure(code: 'offline', message: 'No network connection');
            },
          )
          .toList(),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'offline')),
    );
  });

  test('missing cache plus timeout throws typed timeout failure', () async {
    expect(
      cache
          .read(
            'catalog',
            fetchRemote: () async {
              throw const Failure(code: 'timeout', message: 'Request timed out');
            },
          )
          .toList(),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'timeout')),
    );
  });

  test('emits cache then fresh remote payload', () async {
    await cache.write('catalog', {'data': ['old']});
    final values = await cache
        .read(
          'catalog',
          fetchRemote: () async => {'data': ['new']},
        )
        .toList();
    expect(values.map((v) => v.fromCache), [true, false]);
    expect(values.last.payload['data'], ['new']);
    final stored = await cache.readCache('catalog');
    expect(stored?['data'], ['new']);
  });
}
