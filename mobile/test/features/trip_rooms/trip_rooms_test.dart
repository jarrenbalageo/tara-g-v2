import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/trip_rooms/data/datasources/trip_room_local_data_source.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/trip_rooms/domain/repositories/trip_room_repository.dart';
import 'package:tarag/main.dart';

const _completedDraft = OnboardingDraft(
  currentStep: 4,
  categories: [],
  difficulties: [],
  completedLocally: true,
);

const roomId = '22222222-2222-2222-2222-222222222222';
const _pulagId = '11111111-1111-1111-1111-111111111111';

Map<String, dynamic> roomJson({required bool isHost}) => {
  'id': roomId,
  'title': 'Pulag sunrise climb',
  'status': 'open',
  'target_at': '2026-12-31T09:00:00Z',
  'max_slots': 10,
  'joined_count': 2,
  'is_full': false,
  'invite_expires_at': '2027-01-06T00:00:00Z',
  'completed_at': null,
  'cancelled_at': null,
  'created_at': '2026-12-30T00:00:00Z',
  'destination': {
    'id': _pulagId,
    'name': 'Mount Pulag',
    'slug': 'mount-pulag',
    'category': 'peak',
    'difficulty': 'major',
    'region': 'CAR',
  },
  'host': {
    'user_id': 'host-1',
    'display_name': 'Host Hanna',
    'avatar_url': null,
  },
  'is_host': isHost,
  'my_user_id': isHost ? 'host-1' : 'guest-1',
  'my_membership_status': 'joined',
  'my_attendance_status': 'pending',
  'members': [
    {
      'user_id': 'host-1',
      'display_name': 'Host Hanna',
      'avatar_url': null,
      'role': 'host',
      'joined_at': '2026-12-30T00:00:00Z',
      'attendance_status': 'pending',
    },
    {
      'user_id': 'guest-1',
      'display_name': 'Guest Gino',
      'avatar_url': null,
      'role': 'member',
      'joined_at': '2026-12-30T01:00:00Z',
      'attendance_status': 'pending',
    },
  ],
  'addons': [
    {
      'id': 'addon-1',
      'name': 'Porter',
      'capacity': 2,
      'is_active': true,
      'selected_count': 0,
      'selected_by_me': false,
    },
  ],
  'attendance': [
    {
      'user_id': 'host-1',
      'status': 'pending',
      'confirmed_at': null,
      'checkin_id': null,
    },
    {
      'user_id': 'guest-1',
      'status': 'pending',
      'confirmed_at': null,
      'checkin_id': null,
    },
  ],
};

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

class Server {
  bool offline = false;
  bool roomFull = false;
  bool detailIsHost = true;
  List<Map<String, dynamic>> roomsList = [];

  late final client = MockClient((request) async {
    final path = request.url.path;
    if (path == '/api/v1/me') {
      return _json({
        'data': {'id': 'u-1', 'email': 'ada@example.com'},
      });
    }
    if (path == '/api/v1/me/onboarding') {
      return _json({
        'data': {'id': 'u-1'},
      });
    }
    if (path == '/api/v1/destinations') {
      return _json({
        'data': [],
        'meta': {'next_cursor': null},
      });
    }
    if (path == '/api/v1/me/check-ins') {
      return _json({'data': []});
    }
    if (path == '/api/v1/me/stats') {
      return _json({
        'data': {
          'verified_count': 0,
          'manual_count': 0,
          'current_month_points': 0,
          'total_points': 0,
        },
      });
    }
    if (path == '/api/v1/discovery/pick') {
      return _json({
        'data': null,
        'meta': {'relax': <String>[]},
      });
    }
    if (path == '/api/v1/me/saved-destinations') {
      if (offline) throw http.ClientException('offline');
      return _json({'data': []});
    }
    if (path.startsWith('/api/v1/me/saved-destinations/')) {
      if (offline) throw http.ClientException('offline');
      return _json({
        'data': {'destination_id': _pulagId, 'saved': true},
      });
    }
    if (path == '/api/v1/trip-rooms') {
      if (offline) throw http.ClientException('offline');
      return _json({'data': roomsList});
    }
    if (path == '/api/v1/trip-rooms/join') {
      if (offline) throw http.ClientException('offline');
      if (roomFull) {
        return _json({
          'code': 'room_full',
          'message': 'This room is full.',
        }, 409);
      }
      return _json({'data': roomJson(isHost: false)});
    }
    if (path == '/api/v1/trip-rooms/$roomId') {
      if (offline) throw http.ClientException('offline');
      return _json({'data': roomJson(isHost: detailIsHost)});
    }
    if (path.startsWith('/api/v1/trip-rooms/')) {
      if (offline) throw http.ClientException('offline');
      if (path.endsWith('/invite/rotate')) {
        return _json({
          'data': {
            'invite_token': 'tok-new',
            'invite_url': 'https://tarag.pages.dev/j/tok-new',
            'invite_expires_at': '2027-01-06T00:00:00Z',
          },
        });
      }
      if (path.endsWith('/attendance/confirm')) {
        return _json({
          'data': {'user_id': 'guest-1', 'status': 'attended'},
        });
      }
      if (path.endsWith('/addons') && request.method == 'POST') {
        return _json({
          'data': {
            'id': 'addon-2',
            'name': 'Guide',
            'capacity': null,
            'is_active': true,
            'selected_count': 0,
            'selected_by_me': false,
          },
        }, 201);
      }
      return _json({'data': roomJson(isHost: detailIsHost)});
    }
    return http.Response('{}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Server server;

  setUp(() async {
    server = Server();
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

  test('offline reads fail but the saved room stays readable', () async {
    final repo = getIt<TripRoomRepository>();
    await repo.room(roomId);

    server.offline = true;
    await expectLater(repo.room(roomId), throwsA(isA<Failure>()));
    final cached = await repo.cachedRoom(roomId);
    expect(cached!.$1.title, 'Pulag sunrise climb');
    expect(cached.$2, isNotNull);
  });

  test(
    'invite link is kept for the session but never cached on disk',
    () async {
      final repo = getIt<TripRoomRepository>();
      final invite = await repo.rotateInvite(roomId);
      expect((await repo.room(roomId)).inviteUrl, invite.url);

      final onDisk = await getIt<TripRoomLocalDataSource>().readRoom(roomId);
      expect(onDisk!.$1.inviteUrl, isNull);
    },
  );

  Future<void> openTab(WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('host sees room card and host actions in detail', (tester) async {
    server.roomsList = [roomJson(isHost: true)];
    await openTab(tester);

    expect(find.text('Pulag sunrise climb'), findsOneWidget);
    expect(find.text('2/10'), findsOneWidget);

    await tapText(tester, 'Pulag sunrise climb');
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(find.text('Lock room'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Porter'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Guest Gino'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Guest Gino'), findsOneWidget);
  });

  testWidgets('joining with a token opens the room as a member', (
    tester,
  ) async {
    server.detailIsHost = false;
    await openTab(tester);

    await tester.tap(find.byTooltip('Join a trip'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tok123');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm attendance'), findsOneWidget);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(find.text('Leave room'), findsOneWidget);
    expect(find.text('Lock room'), findsNothing);
  });

  testWidgets('full room join shows the server message', (tester) async {
    server.roomFull = true;
    await openTab(tester);

    await tester.tap(find.byTooltip('Join a trip'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tok123');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.text('This room is full.'), findsOneWidget);
  });

  testWidgets('fits a small phone at 200% text', (tester) async {
    server.roomsList = [roomJson(isHost: true)];
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openTab(tester);
    await tapText(tester, 'Pulag sunrise climb');
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline shows the saved room with its last updated time', (
    tester,
  ) async {
    server.roomsList = [roomJson(isHost: true)];
    await openTab(tester);
    server.offline = true;
    await tapText(tester, 'Pulag sunrise climb');

    expect(find.text('No network connection.'), findsOneWidget);
    expect(find.textContaining('Last updated'), findsOneWidget);
  });

  testWidgets('trip time is shown in local time', (tester) async {
    server.roomsList = [roomJson(isHost: true)];
    await openTab(tester);
    final local = DateTime.parse('2026-12-31T09:00:00Z').toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = '${local.minute}'.padLeft(2, '0');
    expect(find.textContaining(', $hour:$minute'), findsOneWidget);
  });

  testWidgets('host replaces the invite, then can copy it again', (
    tester,
  ) async {
    server.roomsList = [roomJson(isHost: true)];
    await openTab(tester);
    await tapText(tester, 'Pulag sunrise climb');

    await tapText(tester, 'New invite link');
    expect(find.text('The current link will stop working.'), findsOneWidget);
    await tester.tap(find.text('New invite link').last);
    await tester.pumpAndSettle();

    expect(find.text('Copy invite link'), findsOneWidget);
  });

  testWidgets('list refreshes after joining a room', (tester) async {
    server.detailIsHost = false;
    await openTab(tester);
    expect(find.text('No trips yet.'), findsOneWidget);

    server.roomsList = [roomJson(isHost: false)];
    await tester.tap(find.byTooltip('Join a trip'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tok123');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('No trips yet.'), findsNothing);
    expect(find.text('Pulag sunrise climb'), findsOneWidget);
  });

  testWidgets('create page fits a small phone at 200% text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openTab(tester);
    await tester.tap(find.byTooltip('Create trip room'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('7 days'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });
}
