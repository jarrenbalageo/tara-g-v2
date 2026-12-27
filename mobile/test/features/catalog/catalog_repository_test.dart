import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:tarag/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() => db.close());

  CatalogRepositoryImpl repoWith(MockClient client) {
    return CatalogRepositoryImpl(
      remote: CatalogRemoteDataSource(
        ApiClient(baseUrl: 'http://example.test', httpClient: client),
      ),
      local: CatalogLocalDataSource(db),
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

  const pulagDetail = {
    ...pulagList,
    'province': 'Benguet',
    'municipality': 'Kabayan',
    'estimated_duration_minutes': 480,
    'jump_off_name': 'Ambangeg',
    'claim_radius_m': 100,
    'trail': {
      'id': 'trail-pulag',
      'name': 'Ambangeg Trail',
      'difficulty': 'major',
      'access_status': 'open',
      'access_status_source_url': 'https://example.test/pulag',
      'access_status_checked_at': '2026-12-20T00:00:00Z',
      'registration_required': true,
      'registration_note': 'Register at DENR',
      'guide_required': false,
      'fees_text': 'PHP 150',
    },
  };

  Future<void> seedCached({
    required Map<String, dynamic> payload,
    int claimRadiusM = 100,
  }) {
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
            claimRadiusM: claimRadiusM,
            accessStatus: Value(payload['access_status'] as String),
            accessStatusCheckedAt:
                Value(payload['access_status_checked_at'] as String?),
            payload: jsonEncode(payload),
            fetchedAt: '2026-12-26T00:00:00.000Z',
          ),
        );
  }

  test('list emits cache first, then remote, and writes cached_destinations',
      () async {
    await seedCached(payload: pulagList);
    final repo = repoWith(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/destinations');
        expect(request.url.queryParameters.containsKey('cursor'), isFalse);
        return http.Response(
          jsonEncode({
            'data': [
              {...pulagList, 'name': 'Mount Pulag Updated'},
            ],
            'meta': {'next_cursor': 'cursor-2'},
          }),
          200,
        );
      }),
    );

    final events = await repo.watchList().toList();
    expect(events, hasLength(2));
    expect(events[0].fromCache, isTrue);
    expect(events[0].items.single.name, 'Mount Pulag');
    expect(events[0].items.single.slug, 'mount-pulag');
    expect(events[1].fromCache, isFalse);
    expect(events[1].items.single.name, 'Mount Pulag Updated');
    expect(events[1].nextCursor, 'cursor-2');

    final rows = await db.select(db.cachedDestinations).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Mount Pulag Updated');
    expect(rows.single.claimRadiusM, 100);
    final stored = jsonDecode(rows.single.payload) as Map<String, dynamic>;
    expect(stored['slug'], 'mount-pulag');
    expect(DateTime.parse(rows.single.fetchedAt).isUtc, isTrue);

    final cacheEntries = await db.select(db.cacheEntries).get();
    expect(cacheEntries, isEmpty);
  });

  test('list offline with cache returns cached rows', () async {
    await seedCached(payload: pulagList);
    final repo = repoWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );

    final events = await repo.watchList().toList();
    expect(events, hasLength(1));
    expect(events.single.fromCache, isTrue);
    expect(events.single.items.single.id, pulagList['id']);
    expect(events.single.items.single.name, 'Mount Pulag');
  });

  test('list offline with empty cache throws Failure(code: offline)', () async {
    final repo = repoWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );

    await expectLater(
      repo.watchList().toList(),
      throwsA(
        isA<Failure>().having((failure) => failure.code, 'code', 'offline'),
      ),
    );
  });

  test('list filters cached rows by category and difficulty when offline',
      () async {
    await seedCached(payload: pulagList);
    await seedCached(payload: minesList);
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.queryParameters['category'], 'viewpoint');
        expect(request.url.queryParameters['difficulty'], 'minor');
        throw http.ClientException('connection failed');
      }),
    );

    final events = await repo
        .watchList(category: 'viewpoint', difficulty: 'minor')
        .toList();
    expect(events, hasLength(1));
    expect(events.single.fromCache, isTrue);
    expect(events.single.items, hasLength(1));
    expect(events.single.items.single.slug, 'mines-view-park');
    expect(events.single.items.single.category, 'viewpoint');
    expect(events.single.items.single.difficulty, 'minor');
  });

  test('detail emits cached payload first, then remote', () async {
    await seedCached(payload: pulagList);
    final repo = repoWith(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.path,
          '/api/v1/destinations/${pulagList['id']}',
        );
        return http.Response(jsonEncode({'data': pulagDetail}), 200);
      }),
    );

    final events = await repo.watchDetail(pulagList['id'] as String).toList();
    expect(events, hasLength(2));
    expect(events[0].fromCache, isTrue);
    expect(events[0].destination.name, 'Mount Pulag');
    expect(events[0].destination.trail, isNull);
    expect(events[1].fromCache, isFalse);
    expect(events[1].destination.province, 'Benguet');
    expect(events[1].destination.claimRadiusM, 100);
    expect(events[1].destination.trail, isNotNull);
    expect(events[1].destination.trail!.name, 'Ambangeg Trail');
    expect(events[1].destination.trail!.registrationRequired, isTrue);

    final row = await (db.select(db.cachedDestinations)
          ..where((t) => t.id.equals(pulagList['id'] as String)))
        .getSingle();
    final stored = jsonDecode(row.payload) as Map<String, dynamic>;
    expect(stored['slug'], 'mount-pulag');
    expect(stored['trail'], isA<Map>());
    expect(row.claimRadiusM, 100);
  });

  test('detail 404 throws Failure(code: not_found)', () async {
    final repo = repoWith(
      MockClient((request) async {
        expect(
          request.url.path,
          '/api/v1/destinations/missing-id',
        );
        return http.Response(
          '{"code":"not_found","message":"Destination not found"}',
          404,
        );
      }),
    );

    await expectLater(
      repo.watchDetail('missing-id').toList(),
      throwsA(
        isA<Failure>().having((failure) => failure.code, 'code', 'not_found'),
      ),
    );
  });

  test('detail 404 with cache throws Failure(code: not_found)', () async {
    await seedCached(payload: pulagList);
    final repo = repoWith(
      MockClient((request) async {
        expect(
          request.url.path,
          '/api/v1/destinations/${pulagList['id']}',
        );
        return http.Response(
          '{"code":"not_found","message":"Destination not found"}',
          404,
        );
      }),
    );

    await expectLater(
      repo.watchDetail(pulagList['id'] as String).toList(),
      throwsA(
        isA<Failure>().having((failure) => failure.code, 'code', 'not_found'),
      ),
    );
  });

  test(
      'detail 404 with cache deletes the row so a later offline watchDetail does not emit it',
      () async {
    await seedCached(payload: pulagList);
    var online = true;
    final repo = repoWith(
      MockClient((request) async {
        expect(
          request.url.path,
          '/api/v1/destinations/${pulagList['id']}',
        );
        if (!online) {
          throw http.ClientException('connection failed');
        }
        return http.Response(
          '{"code":"not_found","message":"Destination not found"}',
          404,
        );
      }),
    );

    await expectLater(
      repo.watchDetail(pulagList['id'] as String).toList(),
      throwsA(
        isA<Failure>().having((failure) => failure.code, 'code', 'not_found'),
      ),
    );

    final remaining = await (db.select(db.cachedDestinations)
          ..where((t) => t.id.equals(pulagList['id'] as String)))
        .get();
    expect(remaining, isEmpty);

    online = false;
    await expectLater(
      repo.watchDetail(pulagList['id'] as String).toList(),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.code,
          'code',
          anyOf('not_found', 'offline'),
        ),
      ),
    );
  });

  test('list upsert keeps cached claimRadiusM when list payload omits it',
      () async {
    await seedCached(payload: pulagDetail, claimRadiusM: 150);
    final repo = repoWith(
      MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [pulagList],
            'meta': {'next_cursor': null},
          }),
          200,
        );
      }),
    );

    await repo.watchList().toList();
    final row = await db.select(db.cachedDestinations).getSingle();
    expect(row.claimRadiusM, 150);
    final stored = jsonDecode(row.payload) as Map<String, dynamic>;
    expect(stored['slug'], 'mount-pulag');
    expect(stored['trail'], isA<Map>());
  });

  test(
      'list refresh overlays access_status onto cached trail and keeps registration and fees',
      () async {
    await seedCached(payload: pulagDetail);
    final closedList = {
      ...pulagList,
      'access_status': 'closed',
      'access_status_checked_at': '2026-12-27T00:00:00Z',
    };
    final repo = repoWith(
      MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [closedList],
            'meta': {'next_cursor': null},
          }),
          200,
        );
      }),
    );

    await repo.watchList().toList();
    final row = await db.select(db.cachedDestinations).getSingle();
    final stored = jsonDecode(row.payload) as Map<String, dynamic>;
    final trail = stored['trail'] as Map<String, dynamic>;
    expect(trail['access_status'], 'closed');
    expect(trail['access_status_checked_at'], '2026-12-27T00:00:00Z');
    expect(trail['registration_required'], isTrue);
    expect(trail['registration_note'], 'Register at DENR');
    expect(trail['fees_text'], 'PHP 150');
    expect(trail['id'], 'trail-pulag');
    expect(trail['name'], 'Ambangeg Trail');
  });

  test('Destination maps missing registration, guide, and fees as null', () {
    final destination = Destination.fromJson({
      ...pulagDetail,
      'trail': {
        ...pulagDetail['trail'] as Map<String, dynamic>,
        'registration_required': null,
        'guide_required': null,
        'fees_text': null,
      },
    });
    expect(destination.trail!.registrationRequired, isNull);
    expect(destination.trail!.guideRequired, isNull);
    expect(destination.trail!.feesText, isNull);
  });
}
