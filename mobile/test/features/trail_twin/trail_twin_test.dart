import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/trail_twin/domain/repositories/trail_twin_repository.dart';
import 'package:tarag/l10n/app_localizations.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

class _MockTrailTwinServer {
  bool optIn = true;
  bool publicRecaps = false;
  bool offline = false;
  int shareCalls = 0;

  late final client = MockClient((request) async {
    if (offline) throw http.ClientException('offline');
    final path = request.url.path;
    if (path.startsWith('/api/v1/me/recaps/') && request.method == 'GET') {
      return _json({
        'data': {
          'period': '2026-Q3',
          'status': 'ready',
          'recap': {
            'id': 'recap-1',
            'payload_version': 'v1',
            'payload': {
              'period': '2026-Q3',
              'visit_count': 4,
              'verified_count': 3,
              'total_elevation_m': 7200,
              'activity_days': 5,
              'difficulty_mix': {'minor': 1, 'major': 2, 'technical': 0},
              'preferred_regions': ['CAR'],
            },
            'share_card_status': null,
          },
          'privacy': {
            'trail_twin_opt_in': optIn,
            'public_recaps': publicRecaps,
          },
        },
      });
    }
    if (path.startsWith('/api/v1/me/trail-twin/')) {
      return _json({
        'data': {
          'period': '2026-Q3',
          'status': optIn ? 'matched' : 'opted_out',
          'match': optIn
              ? {
                  'id': 'match-1',
                  'match_score': 0.88,
                  'explanation': {
                    'shared_regions': ['CAR'],
                  },
                  'twin': {'display_name': 'Alex', 'avatar_url': null},
                }
              : null,
        },
      });
    }
    if (path == '/api/v1/me/privacy' && request.method == 'PATCH') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body.containsKey('trail_twin_opt_in')) {
        optIn = body['trail_twin_opt_in'] == true;
      }
      if (body.containsKey('public_recaps')) {
        publicRecaps = body['public_recaps'] == true;
      }
      return _json({
        'data': {'trail_twin_opt_in': optIn, 'public_recaps': publicRecaps},
      });
    }
    if (path.endsWith('/share') && request.method == 'POST') {
      shareCalls++;
      return _json({
        'data': {
          'share_url': 'https://tarag.test/recaps/tok-1',
          'share_card_status': 'pending',
        },
      }, 201);
    }
    return http.Response('{}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MockTrailTwinServer server;

  setUp(() async {
    server = _MockTrailTwinServer();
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

  Widget app() => MaterialApp(
    theme: TaragTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateRoute: AppRouter.onGenerateRoute,
    onGenerateInitialRoutes: (_) => [
      AppRouter.onGenerateRoute(const RouteSettings(name: AppRouter.trailTwin)),
    ],
  );

  test('last recap remains readable offline from cache', () async {
    final repo = getIt<TrailTwinRepository>();
    final live = await repo.load('latest');
    expect(live.fromCache, isFalse);
    expect(live.recap?.verifiedCount, 3);

    server.offline = true;
    final cached = await repo.load('latest');
    expect(cached.fromCache, isTrue);
    expect(cached.recap?.verifiedCount, 3);
  });

  testWidgets('renders recap, privacy toggle enables share', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.text('7,200 m'), findsOneWidget);

    // Enable public recaps so Share button activates.
    await tester.ensureVisible(find.text('Public recaps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Public recaps'));
    await tester.pumpAndSettle();
    expect(server.publicRecaps, isTrue);

    await tester.ensureVisible(find.text('Share recap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share recap'));
    await tester.pumpAndSettle();
    expect(server.shareCalls, 1);
    expect(copied, 'https://tarag.test/recaps/tok-1');
    expect(find.text('Share link copied'), findsOneWidget);

    // Swipe to the Trail Twin reveal card.
    await tester.ensureVisible(find.byType(PageView));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('88% MATCH'), findsOneWidget);
  });

  testWidgets('opting out hides the twin; layout survives 200% text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 780)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byType(PageView), const Offset(-340, 0));
      await tester.pumpAndSettle();
    }
    expect(find.text('Alex'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Trail Twin matching'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Trail Twin matching'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trail Twin matching'));
    await tester.pumpAndSettle();
    expect(server.optIn, isFalse);
    expect(find.text('Alex'), findsNothing);
  });
}
