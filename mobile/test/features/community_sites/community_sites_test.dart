import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/domain/repositories/community_site_repository.dart';
import 'package:tarag/l10n/app_localizations.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

class _MockServer {
  final List<Map<String, dynamic>> submissions = [];
  List<Map<String, dynamic>> nearbyDestinations = [];

  late final client = MockClient((request) async {
    final path = request.url.path;
    if (path == '/api/v1/me/submissions') {
      return _json({'data': submissions});
    }
    if (path == '/api/v1/submissions/nearby') {
      return _json({
        'data': {
          'destinations': nearbyDestinations,
          'submissions': <Object>[],
        },
      });
    }
    if (path == '/api/v1/submissions' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final created = {
        'id': 'sub-1',
        'name': body['name'],
        'category': body['category'],
        'region': body['region'],
        'latitude': body['latitude'],
        'longitude': body['longitude'],
        'status': 'pending',
        'verified_visit_count': 0,
        'eligible_for_review': false,
      };
      submissions.insert(0, created);
      return _json({'data': created}, 201);
    }
    if (path.endsWith('/withdraw') && request.method == 'POST') {
      submissions.first['status'] = 'withdrawn';
      return _json({'data': submissions.first});
    }
    return http.Response('{}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MockServer server;

  setUp(() async {
    server = _MockServer();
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

  Widget app(String initialRoute) => MaterialApp(
    theme: TaragTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateRoute: AppRouter.onGenerateRoute,
    onGenerateInitialRoutes: (_) => [
      AppRouter.onGenerateRoute(RouteSettings(name: initialRoute)),
    ],
  );

  test('draft pin persists locally and clears on submit', () async {
    final repo = getIt<CommunitySiteRepository>();
    const draft = SubmissionDraft(
      name: 'Draft Peak',
      latitude: '16.6',
      longitude: '120.8',
    );
    await repo.saveDraft(draft);
    expect((await repo.readDraft())?.name, 'Draft Peak');

    await repo.submit(draft);
    expect(await repo.readDraft(), isNull);
  });

  testWidgets('submit flow shows duplicate warning, submits, and withdraws', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.nearbyDestinations = [
      {'id': 'd-1', 'name': 'Mount Pulag', 'distance_m': 120.0},
    ];
    await tester.pumpWidget(app(AppRouter.communitySites));
    await tester.pumpAndSettle();

    expect(find.text('No submissions yet.'), findsOneWidget);

    await tester.tap(find.text('Submit a site'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Site name'),
      'North Ridge',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Latitude'), '16.6');
    await tester.enterText(
      find.widgetWithText(TextField, 'Longitude'),
      '120.8',
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Possible duplicate: Mount Pulag'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('North Ridge'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('WITHDRAWN'), findsOneWidget);
  });

  testWidgets('submit page fits a small phone at 200% text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(app(AppRouter.communitySiteNew));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
