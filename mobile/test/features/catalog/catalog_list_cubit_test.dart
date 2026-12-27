import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:tarag/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:tarag/features/catalog/domain/usecases/list_destinations.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  CatalogListCubit? cubit;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await cubit?.close();
    await db.close();
  });

  CatalogListCubit cubitWith(MockClient client) {
    return CatalogListCubit(
      listDestinations: ListDestinations(
        CatalogRepositoryImpl(
          remote: CatalogRemoteDataSource(
            ApiClient(baseUrl: 'http://example.test', httpClient: client),
          ),
          local: CatalogLocalDataSource(db),
        ),
      ),
    );
  }

  const pulagList = {
    'id': '11111111-1111-1111-1111-111111111111',
    'name': 'Mount Pulag',
    'slug': 'mount-pulag',
    'category': 'peak',
    'difficulty': 'major',
    'region': 'CAR',
    'elevation_m': 2922,
    'latitude': 16.596,
    'longitude': 120.899,
    'access_status': 'open',
    'access_status_checked_at': '2026-12-20T00:00:00Z',
  };

  const minesList = {
    'id': '22222222-2222-2222-2222-222222222222',
    'name': 'Mines View Park',
    'slug': 'mines-view-park',
    'category': 'viewpoint',
    'difficulty': 'minor',
    'region': 'CAR',
    'elevation_m': 1500,
    'latitude': 16.42,
    'longitude': 120.62,
    'access_status': 'open',
    'access_status_checked_at': '2026-12-20T00:00:00Z',
  };

  Future<void> seedCached(Map<String, dynamic> payload) {
    return db.into(db.cachedDestinations).insert(
          CachedDestinationsCompanion.insert(
            id: payload['id'] as String,
            name: payload['name'] as String,
            category: payload['category'] as String,
            difficulty: payload['difficulty'] as String,
            region: payload['region'] as String,
            latitude: (payload['latitude'] as num).toDouble(),
            longitude: (payload['longitude'] as num).toDouble(),
            elevationM: Value(payload['elevation_m'] as int?),
            claimRadiusM: 100,
            accessStatus: Value(payload['access_status'] as String),
            accessStatusCheckedAt:
                Value(payload['access_status_checked_at'] as String?),
            payload: jsonEncode(payload),
            fetchedAt: '2026-12-26T00:00:00.000Z',
          ),
        );
  }

  http.Response listResponse(
    List<Map<String, dynamic>> data, {
    String? nextCursor,
  }) {
    return http.Response(
      jsonEncode({
        'data': data,
        'meta': {'next_cursor': nextCursor},
      }),
      200,
    );
  }

  test('first load emits cached items then remote items', () async {
    await seedCached(pulagList);
    cubit = cubitWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/destinations');
        expect(request.url.queryParameters.containsKey('cursor'), isFalse);
        return listResponse([
          {...pulagList, 'name': 'Mount Pulag Updated'},
        ]);
      }),
    );

    final states = <CatalogListState>[];
    final sub = cubit!.stream.listen(states.add);
    await cubit!.load();
    await sub.cancel();

    expect(
      states.any(
        (state) =>
            state.fromCache &&
            state.items.single.name == 'Mount Pulag' &&
            state.failure == null,
      ),
      isTrue,
    );
    expect(cubit!.state.loading, isFalse);
    expect(cubit!.state.fromCache, isFalse);
    expect(cubit!.state.empty, isFalse);
    expect(cubit!.state.items.single.name, 'Mount Pulag Updated');
    expect(cubit!.state.failure, isNull);
  });

  test('filter change reloads from page 1 with the new filters', () async {
    final seen = <Map<String, String>>[];
    cubit = cubitWith(
      MockClient((request) async {
        seen.add(Map<String, String>.from(request.url.queryParameters));
        final category = request.url.queryParameters['category'];
        final difficulty = request.url.queryParameters['difficulty'];
        if (category == 'viewpoint' && difficulty == 'minor') {
          return listResponse([minesList]);
        }
        return listResponse([pulagList], nextCursor: 'cursor-2');
      }),
    );

    await cubit!.load();
    expect(cubit!.state.items.single.slug, 'mount-pulag');
    expect(cubit!.state.nextCursor, 'cursor-2');

    await cubit!.setCategory('viewpoint');
    await cubit!.setDifficulty('minor');

    expect(seen.last['category'], 'viewpoint');
    expect(seen.last['difficulty'], 'minor');
    expect(seen.last.containsKey('cursor'), isFalse);
    expect(cubit!.state.items.single.slug, 'mines-view-park');
    expect(cubit!.state.nextCursor, isNull);
    expect(cubit!.state.fromCache, isFalse);
  });

  test('offline with no cache emits failure', () async {
    cubit = cubitWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );

    await cubit!.load();

    expect(cubit!.state.loading, isFalse);
    expect(cubit!.state.items, isEmpty);
    expect(cubit!.state.empty, isFalse);
    expect(cubit!.state.failure, isNotNull);
    expect(cubit!.state.failure!.code, 'offline');
  });

  test('empty remote list emits empty, not failure', () async {
    cubit = cubitWith(
      MockClient((request) async => listResponse(const [])),
    );

    await cubit!.load();

    expect(cubit!.state.loading, isFalse);
    expect(cubit!.state.items, isEmpty);
    expect(cubit!.state.empty, isTrue);
    expect(cubit!.state.failure, isNull);
    expect(cubit!.state.fromCache, isFalse);
  });

  test('offline with cache keeps items and fromCache true', () async {
    await seedCached(pulagList);
    cubit = cubitWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );

    await cubit!.load();

    expect(cubit!.state.loading, isFalse);
    expect(cubit!.state.items.single.name, 'Mount Pulag');
    expect(cubit!.state.fromCache, isTrue);
    expect(cubit!.state.failure, isNull);
    expect(cubit!.state.empty, isFalse);
  });

  test('loadMore appends the next page', () async {
    cubit = cubitWith(
      MockClient((request) async {
        final cursor = request.url.queryParameters['cursor'];
        if (cursor == 'cursor-2') {
          return listResponse([minesList]);
        }
        expect(cursor, isNull);
        return listResponse([pulagList], nextCursor: 'cursor-2');
      }),
    );

    await cubit!.load();
    expect(cubit!.state.items, hasLength(1));
    expect(cubit!.state.nextCursor, 'cursor-2');

    await cubit!.loadMore();

    expect(cubit!.state.items.map((item) => item.slug), [
      'mount-pulag',
      'mines-view-park',
    ]);
    expect(cubit!.state.nextCursor, isNull);
    expect(cubit!.state.fromCache, isFalse);
    expect(cubit!.state.loading, isFalse);
  });

  test('loadMore is a no-op when nextCursor is null', () async {
    var calls = 0;
    cubit = cubitWith(
      MockClient((request) async {
        calls++;
        return listResponse([pulagList]);
      }),
    );

    await cubit!.load();
    expect(cubit!.state.nextCursor, isNull);
    await cubit!.loadMore();

    expect(calls, 1);
    expect(cubit!.state.items, hasLength(1));
  });

  test('loadMore is a no-op while a load is in flight', () async {
    var calls = 0;
    var delay = false;
    cubit = cubitWith(
      MockClient((request) async {
        calls++;
        if (delay) {
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
        expect(request.url.queryParameters.containsKey('cursor'), isFalse);
        return listResponse([pulagList], nextCursor: 'cursor-2');
      }),
    );

    await cubit!.load();
    expect(cubit!.state.nextCursor, 'cursor-2');

    delay = true;
    final pending = cubit!.refresh();
    await cubit!.loadMore();
    await pending;

    expect(calls, 2);
    expect(cubit!.state.nextCursor, 'cursor-2');
    expect(cubit!.state.items, hasLength(1));
  });

  test('refresh reloads the current filters from page 1', () async {
    var calls = 0;
    cubit = cubitWith(
      MockClient((request) async {
        calls++;
        expect(request.url.queryParameters['category'], 'peak');
        expect(request.url.queryParameters.containsKey('cursor'), isFalse);
        final name = calls == 1 ? 'Mount Pulag' : 'Mount Pulag Refreshed';
        return listResponse([
          {...pulagList, 'name': name},
        ]);
      }),
    );

    await cubit!.setCategory('peak');
    expect(cubit!.state.items.single.name, 'Mount Pulag');

    await cubit!.refresh();

    expect(calls, 2);
    expect(cubit!.state.items.single.name, 'Mount Pulag Refreshed');
    expect(cubit!.state.fromCache, isFalse);
  });

  test('server_error with cache keeps items and typed failure', () async {
    await seedCached(pulagList);
    cubit = cubitWith(
      MockClient((request) async {
        return http.Response(
          '{"code":"server_error","message":"Server error"}',
          500,
        );
      }),
    );

    await cubit!.load();

    expect(cubit!.state.loading, isFalse);
    expect(cubit!.state.items.single.name, 'Mount Pulag');
    expect(cubit!.state.failure, isNotNull);
    expect(cubit!.state.failure!.code, 'server_error');
  });
}
