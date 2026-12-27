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
import 'package:tarag/features/catalog/domain/usecases/get_destination.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  DestinationDetailBloc? bloc;

  setUp(() {
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await bloc?.close();
    await db.close();
  });

  DestinationDetailBloc blocWith(MockClient client) {
    return DestinationDetailBloc(
      getDestination: GetDestination(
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

  Future<DestinationDetailState> waitFor(
    bool Function(DestinationDetailState state) done,
  ) {
    if (done(bloc!.state)) return Future.value(bloc!.state);
    return bloc!.stream.firstWhere(done);
  }

  test('requested id emits cached destination then remote', () async {
    await seedCached(pulagList);
    bloc = blocWith(
      MockClient((request) async {
        expect(
          request.url.path,
          '/api/v1/destinations/${pulagList['id']}',
        );
        return http.Response(jsonEncode({'data': pulagDetail}), 200);
      }),
    );

    final states = <DestinationDetailState>[];
    final sub = bloc!.stream.listen(states.add);
    bloc!.add(DestinationDetailRequested(pulagList['id'] as String));
    await waitFor(
      (state) =>
          state.destination?.province == 'Benguet' && state.loading == false,
    );
    await sub.cancel();

    expect(
      states.any(
        (state) =>
            state.destination?.name == 'Mount Pulag' &&
            state.destination?.trail == null,
      ),
      isTrue,
    );
    expect(bloc!.state.loading, isFalse);
    expect(bloc!.state.destination?.province, 'Benguet');
    expect(bloc!.state.destination?.trail?.name, 'Ambangeg Trail');
    expect(bloc!.state.fromCache, isFalse);
    expect(bloc!.state.failure, isNull);
  });

  test('not_found emits not-found failure', () async {
    bloc = blocWith(
      MockClient((request) async {
        return http.Response(
          '{"code":"not_found","message":"Destination not found"}',
          404,
        );
      }),
    );

    bloc!.add(const DestinationDetailRequested('missing-id'));
    final state = await waitFor((s) => s.failure != null);

    expect(state.loading, isFalse);
    expect(state.destination, isNull);
    expect(state.failure!.code, 'not_found');
  });

  test('remote-only detail is not marked fromCache', () async {
    bloc = blocWith(
      MockClient((request) async {
        return http.Response(jsonEncode({'data': pulagDetail}), 200);
      }),
    );

    final states = <DestinationDetailState>[];
    final sub = bloc!.stream.listen(states.add);
    bloc!.add(DestinationDetailRequested(pulagList['id'] as String));
    final state = await waitFor(
      (s) => s.destination?.province == 'Benguet' && s.loading == false,
    );
    await sub.cancel();

    expect(
      states.any((s) => s.destination != null && s.fromCache),
      isFalse,
    );
    expect(state.destination!.trail?.name, 'Ambangeg Trail');
    expect(state.fromCache, isFalse);
    expect(state.failure, isNull);
  });

  test('offline with cache keeps the destination', () async {
    await seedCached(pulagList);
    bloc = blocWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );

    bloc!.add(DestinationDetailRequested(pulagList['id'] as String));
    final state = await waitFor(
      (s) => s.destination != null && s.loading == false,
    );

    expect(state.destination!.name, 'Mount Pulag');
    expect(state.fromCache, isTrue);
    expect(state.failure, isNull);
  });

  test('server_error with cache keeps the destination and typed failure',
      () async {
    await seedCached(pulagList);
    bloc = blocWith(
      MockClient((request) async {
        return http.Response(
          '{"code":"server_error","message":"Server error"}',
          500,
        );
      }),
    );

    bloc!.add(DestinationDetailRequested(pulagList['id'] as String));
    final state = await waitFor((s) => s.failure != null);

    expect(state.loading, isFalse);
    expect(state.destination!.name, 'Mount Pulag');
    expect(state.failure!.code, 'server_error');
  });
}
