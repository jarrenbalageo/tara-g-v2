import 'dart:convert';

import 'package:file_selector/file_selector.dart';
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
import 'package:tarag/features/community_sites/presentation/pages/submit_site_page.dart';
import 'package:tarag/l10n/app_localizations.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

class _MockServer {
  final List<Map<String, dynamic>> submissions = [];
  int nearbyCalls = 0;
  String? lastSubmit;
  List<Map<String, dynamic>> nearbyDestinations = [];

  late final client = MockClient((request) async {
    final path = request.url.path;
    if (path == '/api/v1/me/submissions') {
      return _json({'data': submissions});
    }
    if (path == '/api/v1/submissions/nearby') {
      nearbyCalls++;
      return _json({
        'data': {'destinations': nearbyDestinations, 'submissions': <Object>[]},
      });
    }
    if (path == '/api/v1/submissions' && request.method == 'POST') {
      lastSubmit = request.body;
      final multipart =
          request.headers['content-type']?.startsWith('multipart/') ?? false;
      final body = multipart
          ? <String, dynamic>{'name': 'Uploaded', 'category': 'peak'}
          : jsonDecode(request.body) as Map<String, dynamic>;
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
      final key = body['idempotency_key'] as String?;
      if (key != null) {
        for (final existing in submissions) {
          if (existing['_key'] == key) return _json({'data': existing}, 201);
        }
        created['_key'] = key;
      }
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

  test('resubmitting a draft reuses its idempotency key', () async {
    final repo = getIt<CommunitySiteRepository>();
    const draft = SubmissionDraft(
      name: 'Retry Ridge',
      latitude: '16.6',
      longitude: '120.8',
      idempotencyKey: '123e4567-e89b-12d3-a456-426614174000',
    );

    final first = await repo.submit(draft);
    final second = await repo.submit(draft);
    expect(second.id, first.id);
    expect(server.submissions, hasLength(1));
  });

  testWidgets('submit flow shows duplicate warning, submits, and withdraws', (
    tester,
  ) async {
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
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Possible duplicate: Mount Pulag'),
      findsOneWidget,
    );

    expect(server.nearbyCalls, 1);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('North Ridge'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw this submission?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('WITHDRAWN'), findsOneWidget);
  });

  testWidgets('missing and out-of-range fields are marked', (tester) async {
    await tester.pumpWidget(app(AppRouter.communitySiteNew));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Latitude'), '91');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsNWidgets(2));
    expect(find.text('Check this value'), findsOneWidget);
    expect(server.lastSubmit, isNull);
  });

  testWidgets('attaches a GPX file and uploads the catalog fields', (
    tester,
  ) async {
    await getIt<CommunitySiteRepository>().saveDraft(
      const SubmissionDraft(
        name: 'North Ridge',
        latitude: '16.6',
        longitude: '120.8',
        registrationRequired: true,
        registrationNote: 'Register at the hall',
        guideRequired: false,
        fees: 'PHP 200',
      ),
    );
    var file = XFile.fromData(utf8.encode('x'), path: '/tmp/photo.jpg');
    await tester.pumpWidget(
      MaterialApp(
        theme: TaragTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SubmitSitePage(pickFile: () async => file),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> attach() async {
      await tester.ensureVisible(find.text('Add GPX track'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add GPX track'));
      await tester.pumpAndSettle();
    }

    await attach();
    expect(find.text('Choose a GPX file up to 5 MB.'), findsOneWidget);

    file = XFile.fromData(utf8.encode('<gpx/>'), path: '/tmp/ridge.gpx');
    await attach();
    expect(find.text('ridge.gpx'), findsOneWidget);
    expect(find.text('Choose a GPX file up to 5 MB.'), findsNothing);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final body = server.lastSubmit!;
    expect(body, contains('filename="ridge.gpx"'));
    expect(body, contains('<gpx/>'));
    expect(body, contains('Register at the hall'));
    expect(body, contains('PHP 200'));
    expect(body, matches(RegExp(r'name="guide_required"\s+0\s')));
    expect(body, matches(RegExp(r'name="registration_required"\s+1\s')));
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
