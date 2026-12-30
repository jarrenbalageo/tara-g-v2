import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/leaderboards/domain/repositories/leaderboards_repository.dart';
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
  'id': 'u-1',
  'email': 'ada@example.com',
  'display_name': 'Ada',
  'home_region': 'CAR',
  'email_verified_at': null,
};

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

MockClient _client({bool offline = false}) {
  return MockClient((request) async {
    if (request.url.path == '/api/v1/me') {
      return _json({'data': _userJson});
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
    if (request.url.path.startsWith('/api/v1/leaderboards/')) {
      if (offline) throw http.ClientException('offline');
      if (request.url.path.endsWith('/me')) {
        return _json({
          'data': {
            'period': '2026-12',
            'scope': request.url.queryParameters['scope'] ?? 'global',
            'region': request.url.queryParameters['region'],
            'rank': 1,
            'points': 200,
            'verified_count': 1,
            'best_previous_month_points': 100,
            'generated_at': '2026-12-30T00:00:00Z',
          },
        });
      }
      return _json({
        'data': [
          {
            'rank': 1,
            'user_id': 'u-1',
            'display_name': 'Ada',
            'avatar_url': null,
            'points': 200,
            'verified_count': 1,
          },
        ],
        'meta': {
          'period': '2026-12',
          'scope': request.url.queryParameters['scope'] ?? 'global',
          'region': request.url.queryParameters['region'],
          'generated_at': '2026-12-30T00:00:00Z',
          'next_cursor': null,
        },
      });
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

  test('repository caches snapshot and serves it offline', () async {
    final db = AppDatabase.memory();
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    await configureDependencies(database: db, httpClient: _client());

    final online = await getIt<LeaderboardsRepository>().getBoard();
    expect(online.fromCache, isFalse);
    expect(online.entries.single.displayName, 'Ada');

    await getIt.reset();
    await configureDependencies(
      database: db,
      httpClient: _client(offline: true),
    );
    final cached = await getIt<LeaderboardsRepository>().getBoard();
    expect(cached.fromCache, isTrue);
    expect(cached.entries.single.displayName, 'Ada');
    expect(cached.generatedAt, isNotNull);
  });

  testWidgets('Rankings tab renders board, my rank, and scoring sheet', (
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

    await tester.tap(find.byTooltip('Rankings'));
    await tester.pumpAndSettle();

    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('200 PTS'), findsNWidgets(2));
    expect(find.text('#1'), findsOneWidget);

    await tester.tap(find.text('How scoring works'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('100 pts (minor), 200 pts (major)'),
      findsOneWidget,
    );
  });
}
