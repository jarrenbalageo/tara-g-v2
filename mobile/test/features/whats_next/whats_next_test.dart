import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/whats_next/data/datasources/whats_next_local_data_source.dart';
import 'package:tarag/features/whats_next/domain/repositories/whats_next_repository.dart';
import 'package:tarag/main.dart';

const _completedDraft = OnboardingDraft(
  currentStep: 4,
  categories: [],
  difficulties: [],
  completedLocally: true,
);

const _pulagId = '11111111-1111-1111-1111-111111111111';
const _pulagDetail = {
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

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

MockClient _client({bool offline = false}) {
  return MockClient((request) async {
    if (request.url.path == '/api/v1/me') {
      return _json({'data': {'id': 'u-1', 'email': 'ada@example.com'}});
    }
    if (request.url.path == '/api/v1/me/onboarding') {
      return _json({'data': {'id': 'u-1'}});
    }
    if (request.url.path == '/api/v1/destinations') {
      return _json({'data': [], 'meta': {'next_cursor': null}});
    }
    if (request.url.path == '/api/v1/me/check-ins') {
      return _json({'data': []});
    }
    if (request.url.path == '/api/v1/me/stats') {
      return _json({
        'data': {
          'verified_count': 0,
          'manual_count': 0,
          'current_month_points': 0,
          'total_points': 0,
        },
      });
    }
    if (request.url.path == '/api/v1/discovery/pick') {
      if (offline) throw http.ClientException('offline');
      return _json({
        'data': _pulagDetail,
        'meta': {'eligible_count': 3, 'access_status': 'open'},
      });
    }
    if (request.url.path == '/api/v1/destinations/$_pulagId') {
      if (offline) throw http.ClientException('offline');
      return _json({'data': _pulagDetail});
    }
    if (request.url.path == '/api/v1/me/saved-destinations') {
      if (offline) throw http.ClientException('offline');
      return _json({'data': []});
    }
    if (request.url.path.startsWith('/api/v1/me/saved-destinations/')) {
      if (offline) throw http.ClientException('offline');
      return _json({'data': {'destination_id': _pulagId, 'saved': true}});
    }
    return http.Response('{}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  test('saveDestination queues locally when offline', () async {
    final db = AppDatabase.memory();
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    await configureDependencies(database: db, httpClient: _client(offline: true));

    await getIt<WhatsNextRepository>().saveDestination(_pulagId);

    final ids = await getIt<WhatsNextLocalDataSource>().savedIds();
    expect(ids, contains(_pulagId));
  });

  testWidgets('pick shows next climb card and save toggles label', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    await configureDependencies(
      database: AppDatabase.memory(),
      httpClient: _client(),
    );
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip("What's Next"));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pick for me'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR NEXT CLIMB'), findsWidgets);
    expect(find.text('Mount Pulag'), findsOneWidget);

    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
  });
}
