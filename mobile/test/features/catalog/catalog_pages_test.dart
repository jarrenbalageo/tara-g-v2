import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/pages/destination_detail_page.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_glass_card.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/l10n/app_localizations.dart';
import 'package:tarag/main.dart';

const _completedDraft = OnboardingDraft(
  currentStep: 4,
  categories: [],
  difficulties: [],
  completedLocally: true,
);

const _userJson = {
  'id': 7,
  'email': 'ada@example.com',
  'display_name': 'Ada',
  'home_region': 'CAR',
  'email_verified_at': null,
};

const _pulagId = '11111111-1111-1111-1111-111111111111';
const _daraitanId = '55555555-5555-5555-5555-555555555555';
const _pinatuboId = '44444444-4444-4444-4444-444444444444';
const _minesId = '22222222-2222-2222-2222-222222222222';
const _apoId = '33333333-3333-3333-3333-333333333333';

const _pulagList = {
  'id': _pulagId,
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

const _daraitanList = {
  'id': _daraitanId,
  'name': 'Mount Daraitan',
  'slug': 'mount-daraitan',
  'category': 'peak',
  'difficulty': 'minor',
  'region': 'Region IV-A',
  'elevation_m': 739,
  'latitude': 14.598,
  'longitude': 121.403,
  'access_status': 'open',
  'access_status_checked_at': '2026-12-20T00:00:00Z',
};

const _pinatuboList = {
  'id': _pinatuboId,
  'name': 'Mount Pinatubo',
  'slug': 'mount-pinatubo',
  'category': 'peak',
  'difficulty': 'major',
  'region': 'Region III',
  'elevation_m': 1486,
  'latitude': 15.142,
  'longitude': 120.350,
  'access_status': 'unknown',
  'access_status_checked_at': '2026-09-01T00:00:00Z',
};

const _minesList = {
  'id': _minesId,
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

const _apoList = {
  'id': _apoId,
  'name': 'Mount Apo',
  'slug': 'mount-apo',
  'category': 'peak',
  'difficulty': 'technical',
  'region': 'Region XI',
  'elevation_m': 2954,
  'latitude': 6.987,
  'longitude': 125.271,
  'access_status': 'open',
  'access_status_checked_at': '2026-12-20T00:00:00Z',
};

const _pulagDetail = {
  ..._pulagList,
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

const _daraitanDetail = {
  ..._daraitanList,
  'province': 'Rizal',
  'municipality': 'Tanay',
  'estimated_duration_minutes': 240,
  'jump_off_name': 'Daraitan',
  'claim_radius_m': 100,
  'trail': {
    'id': 'trail-daraitan',
    'name': 'Daraitan Trail',
    'difficulty': 'minor',
    'access_status': 'open',
    'access_status_source_url': 'https://example.test/daraitan',
    'access_status_checked_at': '2026-12-20T00:00:00Z',
    'registration_required': null,
    'registration_note': null,
    'guide_required': null,
    'fees_text': null,
  },
};

const _apoDetail = {
  ..._apoList,
  'province': 'Davao del Sur',
  'municipality': 'Digos',
  'estimated_duration_minutes': 720,
  'jump_off_name': 'Kapatagan',
  'claim_radius_m': 100,
  'trail': {
    'id': 'trail-apo',
    'name': 'Kapatagan Trail',
    'difficulty': 'technical',
    'access_status': 'open',
    'access_status_source_url': 'https://example.test/apo',
    'access_status_checked_at': '2026-12-20T00:00:00Z',
    'registration_required': true,
    'registration_note': null,
    'guide_required': true,
    'fees_text': 'PHP 200',
  },
};

const _pinatuboDetail = {
  ..._pinatuboList,
  'province': 'Zambales',
  'municipality': 'Botolan',
  'estimated_duration_minutes': 360,
  'jump_off_name': 'Santa Juliana',
  'claim_radius_m': 100,
  'trail': {
    'id': 'trail-pinatubo',
    'name': 'Pinatubo Trail',
    'difficulty': 'major',
    'access_status': 'unknown',
    'access_status_source_url': 'https://example.test/pinatubo',
    'access_status_checked_at': '2026-09-01T00:00:00Z',
    'registration_required': null,
    'registration_note': null,
    'guide_required': null,
    'fees_text': null,
  },
};

void _disableAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

http.Response _json(Object body, [int status = 200]) {
  return http.Response(jsonEncode(body), status);
}

http.Response _listResponse(List<Map<String, Object?>> items, {String? cursor}) {
  return _json({
    'data': items,
    'meta': {'next_cursor': cursor},
  });
}

Map<String, Object?>? _detailFor(String id) {
  return switch (id) {
    _pulagId => _pulagDetail,
    _daraitanId => _daraitanDetail,
    _pinatuboId => _pinatuboDetail,
    _apoId => _apoDetail,
    _ => null,
  };
}

Future<void> _pumpSignedIn(
  WidgetTester tester, {
  required http.Client httpClient,
  bool completedOnboarding = true,
}) async {
  _disableAnimations(tester);
  FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
  await configureDependencies(
    database: AppDatabase.memory(),
    httpClient: httpClient,
  );
  if (completedOnboarding) {
    await getIt<SaveOnboardingDraft>()(_completedDraft);
  }
  await tester.pumpWidget(const TaragApp());
}

MockClient _signedInClient({
  List<Map<String, Object?>> items = const [_pulagList, _daraitanList, _pinatuboList],
  String? nextCursor,
  bool failOnboarding = false,
  bool failList = false,
  bool emptyList = false,
  void Function(http.Request request)? onRequest,
}) {
  return MockClient((request) async {
    onRequest?.call(request);
    if (request.url.path == '/api/v1/me') {
      return _json({'data': _userJson});
    }
    if (request.url.path == '/api/v1/me/onboarding') {
      if (failOnboarding) {
        return http.Response(
          '{"code":"server_error","message":"Could not sync onboarding"}',
          500,
        );
      }
      return http.Response('{"data":{"id":7}}', 200);
    }
    if (request.url.path == '/api/v1/auth/logout') {
      return http.Response('{}', 200);
    }
    if (request.method == 'GET' && request.url.path == '/api/v1/destinations') {
      if (failList) {
        return http.Response(
          '{"code":"server_error","message":"Could not load destinations"}',
          500,
        );
      }
      if (emptyList) {
        return _listResponse(const []);
      }
      final category = request.url.queryParameters['category'];
      final difficulty = request.url.queryParameters['difficulty'];
      final cursor = request.url.queryParameters['cursor'];
      var filtered = items;
      if (category != null) {
        filtered = [
          for (final item in filtered)
            if (item['category'] == category) item,
        ];
      }
      if (difficulty != null) {
        filtered = [
          for (final item in filtered)
            if (item['difficulty'] == difficulty) item,
        ];
      }
      if (cursor != null) {
        return _listResponse([_minesList]);
      }
      return _listResponse(filtered, cursor: nextCursor);
    }
    if (request.method == 'GET' &&
        request.url.path.startsWith('/api/v1/destinations/')) {
      final id = request.url.path.split('/').last;
      final detail = _detailFor(id);
      if (detail == null) {
        return http.Response(
          '{"code":"not_found","message":"Destination not found"}',
          404,
        );
      }
      return _json({'data': detail});
    }
    return http.Response('{}', 404);
  });
}

Future<void> _seedCached(
  AppDatabase db,
  Map<String, Object?> payload,
) {
  return db.into(db.cachedDestinations).insert(
        CachedDestinationsCompanion.insert(
          id: payload['id']! as String,
          name: payload['name']! as String,
          category: payload['category']! as String,
          difficulty: payload['difficulty']! as String,
          region: payload['region']! as String,
          latitude: (payload['latitude']! as num).toDouble(),
          longitude: (payload['longitude']! as num).toDouble(),
          elevationM: Value(payload['elevation_m'] as int?),
          claimRadiusM: 100,
          accessStatus: Value(payload['access_status']! as String),
          accessStatusCheckedAt:
              Value(payload['access_status_checked_at'] as String?),
          payload: jsonEncode(payload),
          fetchedAt: '2026-12-26T00:00:00.000Z',
        ),
      );
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _scrollToAndTap(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.scrollUntilVisible(
    finder,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  testWidgets('signed-in launch shows catalog list, not Foundation ready',
      (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('Foundation ready'), findsNothing);
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('Mount Daraitan'), findsOneWidget);
  });

  testWidgets('Sign out is in the app bar and returns to the auth gate',
      (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Sign out')),
      findsOneWidget,
    );
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
    expect(find.text('Catalog'), findsNothing);
  });

  testWidgets('Retry appears only when syncPending is true', (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await getIt<AppDatabase>().close();
    await getIt.reset();

    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(failOnboarding: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Retry')),
      findsOneWidget,
    );
  });

  testWidgets('tapping a row opens detail', (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    await _scrollToAndTap(tester, 'Mount Pulag');
    expect(find.text('Mount Pulag'), findsWidgets);
    expect(find.byType(CatalogGlassCard), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('PHP 150'), findsOneWidget);
    expect(find.text('Catalog'), findsNothing);
  });

  testWidgets('Daraitan detail shows unknown for missing fees, guide, registration',
      (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    await _scrollToAndTap(tester, 'Mount Daraitan');
    expect(find.text('Mount Daraitan'), findsWidgets);
    expect(find.text('Registration'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Fees'), findsOneWidget);
    expect(find.text('unknown'), findsNWidgets(3));
  });

  testWidgets(
      'known registration and guide booleans do not render true or false',
      (tester) async {
    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(
        items: const [_pulagList, _apoList, _daraitanList],
      ),
    );
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, 'Mount Pulag');
    expect(find.text('Register at DENR'), findsOneWidget);
    expect(find.text('true'), findsNothing);
    expect(find.text('false'), findsNothing);
    expect(find.text('No'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _scrollToAndTap(tester, 'Mount Apo');
    expect(find.text('true'), findsNothing);
    expect(find.text('false'), findsNothing);
    expect(find.text('Yes'), findsNWidgets(2));
  });

  testWidgets('no-cache offline list shows arb offline copy', (tester) async {
    await _pumpSignedIn(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          return _json({'data': _userJson});
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        throw http.ClientException('offline');
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('No network connection.'), findsOneWidget);
    expect(find.text('No network connection'), findsNothing);
  });

  testWidgets('no-cache offline detail shows arb offline copy', (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    await configureDependencies(
      database: AppDatabase.memory(),
      httpClient: MockClient((request) async {
        throw http.ClientException('offline');
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DestinationDetailPage(id: _pulagId),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No network connection.'), findsOneWidget);
    expect(find.text('No network connection'), findsNothing);
  });

  testWidgets('Pinatubo shows Status not recently checked', (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    await _scrollToAndTap(tester, 'Mount Pinatubo');
    expect(find.text('Mount Pinatubo'), findsWidgets);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsWidgets);
    expect(find.text('2026-09-01'), findsWidgets);
    expect(find.byType(TaragImagePlaceholder), findsOneWidget);
  });

  testWidgets('empty catalog shows No destinations', (tester) async {
    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(emptyList: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('No destinations'), findsOneWidget);
  });

  testWidgets('list error shows the failure message', (tester) async {
    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(failList: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('Could not load destinations'), findsOneWidget);
  });

  testWidgets('category and difficulty filters reload the list', (tester) async {
    final queries = <Map<String, String>>[];
    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(
        items: const [_pulagList, _minesList],
        onRequest: (request) {
          if (request.url.path == '/api/v1/destinations') {
            queries.add(Map<String, String>.from(request.url.queryParameters));
          }
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButton<String?>), findsNothing);
    expect(find.byType(CatalogFilterChips), findsOneWidget);

    await tester.ensureVisible(find.text('Viewpoint'));
    await tester.tap(find.text('Viewpoint'));
    await tester.pumpAndSettle();
    expect(find.text('Mines View Park'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsNothing);
    expect(queries.any((query) => query['category'] == 'viewpoint'), isTrue);

    await tester.ensureVisible(find.text('All').first);
    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    expect(queries.last.containsKey('category'), isFalse);

    await tester.tap(find.byTooltip('Difficulty'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minor'));
    await tester.pumpAndSettle();
    expect(find.text('Mines View Park'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsNothing);
    expect(queries.any((query) => query['difficulty'] == 'minor'), isTrue);

    await tester.tap(find.byTooltip('Difficulty'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    expect(queries.last.containsKey('difficulty'), isFalse);
  });

  testWidgets('list cards show image placeholders and Pinatubo stale status',
      (tester) async {
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    await tester.pumpAndSettle();
    expect(find.byType(TaragImagePlaceholder), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Mount Pinatubo'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Mount Pinatubo'), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
  });

  testWidgets('loadMore requests the next cursor page', (tester) async {
    final cursors = <String?>[];
    await _pumpSignedIn(
      tester,
      httpClient: _signedInClient(
        items: const [_pulagList],
        nextCursor: 'cursor-2',
        onRequest: (request) {
          if (request.url.path == '/api/v1/destinations') {
            cursors.add(request.url.queryParameters['cursor']);
          }
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mount Pulag'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(cursors.contains('cursor-2'), isTrue);
    expect(find.text('Mines View Park'), findsOneWidget);
  });

  testWidgets('offline cache shows destinations and offline copy', (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    final db = AppDatabase.memory();
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          return _json({'data': _userJson});
        }
        throw http.ClientException('offline');
      }),
    );
    await _seedCached(db, _pulagDetail);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('No network connection.'), findsOneWidget);

    await tester.tap(find.text('Mount Pulag'));
    await tester.pumpAndSettle();
    expect(find.text('Mount Pulag'), findsWidgets);
    expect(find.text('PHP 150'), findsOneWidget);
    expect(find.text('No network connection.'), findsOneWidget);
  });

  testWidgets(
      'online cache-first load does not show No network connection after settle',
      (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    final db = AppDatabase.memory();
    final listGate = Completer<void>();
    final detailGate = Completer<void>();
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          return _json({'data': _userJson});
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/destinations') {
          await listGate.future;
          return _listResponse([_pulagList]);
        }
        if (request.method == 'GET' &&
            request.url.path.startsWith('/api/v1/destinations/')) {
          await detailGate.future;
          return _json({'data': _pulagDetail});
        }
        return http.Response('{}', 404);
      }),
    );
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await _seedCached(db, _pulagDetail);
    await tester.pumpWidget(const TaragApp());
    await _pumpUntilFound(tester, find.text('Mount Pulag'));
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);

    listGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);

    await tester.tap(find.text('Mount Pulag'));
    await _pumpUntilFound(tester, find.text('PHP 150'));
    expect(find.text('PHP 150'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);

    detailGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('PHP 150'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);
  });

  testWidgets(
      'server_error with cache keeps rows and destination and shows typed error',
      (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    final db = AppDatabase.memory();
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          return _json({'data': _userJson});
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/destinations') {
          return http.Response(
            '{"code":"server_error","message":"Could not load destinations"}',
            500,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.startsWith('/api/v1/destinations/')) {
          return http.Response(
            '{"code":"server_error","message":"Could not load destination"}',
            500,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await _seedCached(db, _pulagDetail);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('Could not load destinations'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);

    await tester.tap(find.text('Mount Pulag'));
    await tester.pumpAndSettle();
    expect(find.text('Mount Pulag'), findsWidgets);
    expect(find.text('PHP 150'), findsOneWidget);
    expect(find.text('Could not load destination'), findsOneWidget);
    expect(find.text('No network connection.'), findsNothing);
  });

  testWidgets('missing destination shows Destination not found.', (tester) async {
    await _pumpSignedIn(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          return _json({'data': _userJson});
        }
        if (request.url.path == '/api/v1/destinations') {
          return _listResponse([
            {
              ..._pulagList,
              'id': 'missing-id',
              'name': 'Missing Peak',
            },
          ]);
        }
        if (request.url.path.startsWith('/api/v1/destinations/')) {
          return http.Response(
            '{"code":"not_found","message":"Destination not found"}',
            404,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Missing Peak'));
    await tester.pumpAndSettle();
    expect(find.text('Destination not found.'), findsOneWidget);
  });

  testWidgets('catalog list and detail do not overflow at 320x568 and 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSignedIn(tester, httpClient: _signedInClient());
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('trails'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _scrollToAndTap(tester, 'Mount Pulag');
    expect(find.text('PHP 150'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
