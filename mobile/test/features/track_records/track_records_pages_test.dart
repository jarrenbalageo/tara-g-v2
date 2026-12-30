import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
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

const _pulagDetail = {
  ..._pulagList,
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

http.Response _json(Object body, [int status = 200]) {
  return http.Response(jsonEncode(body), status);
}

MockClient _client() {
  return MockClient((request) async {
    if (request.url.path == '/api/v1/me') {
      return _json({'data': _userJson});
    }
    if (request.url.path == '/api/v1/me/onboarding') {
      return http.Response('{"data":{"id":7}}', 200);
    }
    if (request.method == 'GET' && request.url.path == '/api/v1/destinations') {
      return _json({
        'data': [_pulagList],
        'meta': {'next_cursor': null},
      });
    }
    if (request.method == 'GET' &&
        request.url.path == '/api/v1/destinations/$_pulagId') {
      return _json({'data': _pulagDetail});
    }
    if (request.method == 'POST' &&
        request.url.path == '/api/v1/check-ins/manual') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return _json({
        'data': {
          'id': 'srv-manual-1',
          'destination_id': body['destination_id'],
          'destination_name': 'Mount Pulag',
          'method': 'manual',
          'verification_status': 'not_required',
          'logged_at': body['logged_at'],
          'awarded_points': 0,
        },
      }, 201);
    }
    if (request.method == 'GET' && request.url.path == '/api/v1/me/check-ins') {
      return _json({
        'data': [
          {
            'id': 'srv-gps-1',
            'destination_id': _pulagId,
            'destination_name': 'Mount Pulag',
            'method': 'gps',
            'verification_status': 'verified',
            'logged_at': '2026-12-29T09:00:00.000Z',
            'distance_m': 12.5,
            'awarded_points': 200,
          },
        ],
      });
    }
    if (request.method == 'GET' && request.url.path == '/api/v1/me/stats') {
      return _json({
        'data': {
          'verified_count': 1,
          'manual_count': 0,
          'current_month_points': 200,
          'total_points': 200,
        },
      });
    }
    return http.Response('{}', 404);
  });
}

Future<void> _pumpSignedIn(WidgetTester tester) async {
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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  testWidgets('detail Log climb opens check-in and manual visit saves', (
    tester,
  ) async {
    await _pumpSignedIn(tester);
    await tester.tap(find.text('Mount Pulag'));
    await tester.pumpAndSettle();

    final logClimb = find.text('Log climb');
    await tester.ensureVisible(logClimb);
    await tester.pumpAndSettle();
    await tester.tap(logClimb);
    await tester.pumpAndSettle();

    expect(find.text('Check in with GPS'), findsOneWidget);
    expect(find.text('Manual visit'), findsOneWidget);

    await tester.tap(find.text('Manual visit'));
    await tester.pumpAndSettle();
    expect(find.text('VISIT SAVED'), findsOneWidget);
    expect(find.text('SUMMIT VERIFIED'), findsNothing);
  });

  testWidgets('Track Records page shows stats and verified record', (
    tester,
  ) async {
    await _pumpSignedIn(tester);

    await tester.tap(find.byTooltip('Track Records'));
    await tester.pumpAndSettle();

    expect(find.text('TOTAL POINTS'), findsOneWidget);
    expect(find.text('THIS MONTH'), findsOneWidget);
    expect(find.text('200'), findsNWidgets(2));
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('VERIFIED · +200 PTS'), findsOneWidget);
  });
}
