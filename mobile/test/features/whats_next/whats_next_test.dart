import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';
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

/// Mutable server double: flip [offline] mid-test and inspect [saved].
class _Server {
  bool offline = false;
  bool noMatch = false;
  bool saveFails = false;
  final saved = <String>{};
  Map<String, dynamic>? lastPickBody;

  late final client = MockClient((request) async {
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
    if (offline) throw http.ClientException('offline');
    if (request.url.path == '/api/v1/trip-rooms') {
      return _json({'data': []});
    }
    if (request.url.path == '/api/v1/discovery/pick') {
      lastPickBody = jsonDecode(request.body) as Map<String, dynamic>;
      if (noMatch && lastPickBody!.containsKey('difficulties')) {
        return _json({
          'data': null,
          'meta': {
            'relax': ['difficulties'],
          },
        });
      }
      return _json({
        'data': _pulagDetail,
        'meta': {'eligible_count': 3, 'access_status': 'open'},
      });
    }
    if (request.url.path == '/api/v1/destinations/$_pulagId') {
      return _json({'data': _pulagDetail});
    }
    if (request.url.path == '/api/v1/me/saved-destinations') {
      return _json({
        'data': [if (saved.contains(_pulagId)) _pulagDetail],
      });
    }
    if (request.url.path == '/api/v1/me/saved-destinations/$_pulagId') {
      if (saveFails) return _json({'message': 'Save failed'}, 500);
      request.method == 'PUT' ? saved.add(_pulagId) : saved.remove(_pulagId);
      return _json({
        'data': {'destination_id': _pulagId},
      });
    }
    return http.Response('{}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Server server;

  setUp(() async {
    server = _Server();
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-1'});
    await configureDependencies(
      database: AppDatabase.memory(),
      httpClient: server.client,
    );
  });

  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  test('offline save survives a refresh and reaches the server', () async {
    final repo = getIt<WhatsNextRepository>();
    await repo.fetchDestination(_pulagId);
    server.offline = true;
    await repo.saveDestination(_pulagId);
    expect((await repo.savedDestinations()).single.id, _pulagId);
    expect(server.saved, isEmpty);

    server.offline = false;
    expect((await repo.savedDestinations()).single.id, _pulagId);
    expect(server.saved, {_pulagId});
  });

  test('offline removal is not undone by the server list', () async {
    final repo = getIt<WhatsNextRepository>();
    await repo.saveDestination(_pulagId);
    server.offline = true;
    await repo.unsaveDestination(_pulagId);
    expect(await repo.savedDestinations(), isEmpty);

    server.offline = false;
    expect(await repo.savedDestinations(), isEmpty);
    expect(server.saved, isEmpty);
  });

  test('sign-out drops queued saves and the last pick', () async {
    final repo = getIt<WhatsNextRepository>();
    await repo.fetchDestination(_pulagId);
    server.offline = true;
    await repo.saveDestination(_pulagId);
    await getIt<AuthRepository>().signOut();

    expect(await getIt<WhatsNextLocalDataSource>().pendingSaves(), isEmpty);
    expect(await repo.lastPick(), isNull);
  });

  Future<void> openTab(WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("What's Next"));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('pick, save, and list as planned', (tester) async {
    await openTab(tester);
    await tapText(tester, 'Pick for me');
    expect(find.text('YOUR NEXT CLIMB'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsOneWidget);
    expect(find.text('Pick for me'), findsNothing);

    await tapText(tester, 'Save');
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('PLANNED CLIMBS', skipOffstage: false), findsOneWidget);
  });

  testWidgets('failed save reverts and shows the error', (tester) async {
    server.saveFails = true;
    await openTab(tester);
    await tapText(tester, 'Pick for me');
    await tapText(tester, 'Save');
    expect(find.text('Save'), findsOneWidget);
    expect(
      find.byIcon(Icons.error_outline, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('empty result removes the blocking filter and picks again', (
    tester,
  ) async {
    server.noMatch = true;
    await openTab(tester);
    await tapText(tester, 'Technical');
    await tapText(tester, 'Pick for me');
    expect(find.text('No climbs match. Try removing:'), findsOneWidget);

    await tapText(tester, 'Difficulty');
    expect(server.lastPickBody, isNot(contains('difficulties')));
    expect(find.text('Mount Pulag'), findsOneWidget);
  });

  testWidgets('last pick shows offline', (tester) async {
    await getIt<WhatsNextRepository>().fetchDestination(_pulagId);
    server.offline = true;
    await openTab(tester);
    expect(find.text('YOUR NEXT CLIMB'), findsOneWidget);
    expect(find.text('Mount Pulag'), findsOneWidget);
  });

  testWidgets('fits a small phone at 200% text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openTab(tester);
    await tapText(tester, 'Pick for me');
    await tapText(tester, 'Save');
    expect(tester.takeException(), isNull);
  });
}
