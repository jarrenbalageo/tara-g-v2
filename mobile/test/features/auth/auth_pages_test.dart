import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_scene.dart';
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

const _consentBody =
    'taraG uses your location and summit evidence to verify climbs. Raw GPS evidence is kept 12 months, then reduced to the verified result.';

http.Response? _catalogStub(http.Request request) {
  if (request.method == 'GET' && request.url.path == '/api/v1/destinations') {
    return http.Response(
      '{"data":[],"meta":{"next_cursor":null}}',
      200,
    );
  }
  return null;
}

void _disableAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Future<void> _overrideApi(http.Client client) async {
  if (getIt.isRegistered<ApiClient>()) {
    await getIt.unregister<ApiClient>();
  }
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: 'http://example.test',
      httpClient: client,
      readToken: getIt<SecureTokenStore>().read,
    ),
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  http.Client? httpClient,
  Map<String, String> tokens = const {},
  bool completedOnboarding = true,
}) async {
  _disableAnimations(tester);
  FlutterSecureStorage.setMockInitialValues(Map<String, String>.from(tokens));
  await configureDependencies(database: AppDatabase.memory());
  if (httpClient != null) {
    await _overrideApi(httpClient);
  }
  if (completedOnboarding) {
    await getIt<SaveOnboardingDraft>()(_completedDraft);
  }
  await tester.pumpWidget(const TaragApp());
}

Future<void> _openRegister(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Register'));
  await tester.pumpAndSettle();
}

Future<void> _openSignIn(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
  await tester.pumpAndSettle();
}

Future<void> _fillRegister(
  WidgetTester tester, {
  required String password,
  required String confirmation,
}) async {
  await tester.enterText(find.bySemanticsLabel('Display name'), 'Ada');
  await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
  await tester.enterText(find.bySemanticsLabel('Password'), password);
  await tester.enterText(find.bySemanticsLabel('Confirm password'), confirmation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  testWidgets('auth gate shows Register and Sign in, no climb, no permission',
      (tester) async {
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
    expect(find.byType(OnboardingScene), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
      'Register Continue without matching passwords shows a field error and does not open consent',
      (tester) async {
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password2',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is InputDecorator && widget.decoration.errorText != null,
      ),
      findsWidgets,
    );
  });

  testWidgets('Consent Agree is required; Decline stays on consent and creates no request',
      (tester) async {
    var registerCalls = 0;
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/register') {
          registerCalls++;
        }
        return http.Response('{}', 500);
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);
    expect(registerCalls, 0);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);
    expect(registerCalls, 0);
  });

  testWidgets('Privacy notice link opens the in-app page with GPS 12-month retention copy',
      (tester) async {
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy notice'));
    await tester.pumpAndSettle();
    expect(find.text(_consentBody), findsWidgets);
    expect(find.textContaining('12 months'), findsWidgets);
  });

  testWidgets('Sign in with a fake 401 shows Email or password is incorrect.',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/login');
        return http.Response(
          '{"code":"unauthenticated","message":"Login required"}',
          401,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.text('Foundation ready'), findsNothing);
  });

  testWidgets('Sign in 422 with field errors shows the API field error',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/login');
        return http.Response(
          '{"code":"validation","message":"Validation failed","errors":{"email":["The email field is required."]}}',
          422,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('The email field is required.'), findsOneWidget);
    expect(find.text('Validation failed'), findsNothing);
  });

  testWidgets('Sign in offline shows the arb offline string', (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        throw http.ClientException('offline');
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('No network connection.'), findsOneWidget);
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields[0].controller?.text, 'ada@example.com');
    expect(fields[1].controller?.text, 'password1');
  });

  testWidgets('Sign in timeout shows the arb timeout string', (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        throw TimeoutException('timed out');
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Request timed out.'), findsOneWidget);
  });

  testWidgets('Successful fake login opens Catalog and Sign out',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') {
          return http.Response(
            jsonEncode({
              'data': {'token': 'tok-login', 'user': _userJson},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        final catalog = _catalogStub(request);
        if (catalog != null) return catalog;
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
    expect(find.text('Foundation ready'), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets(
      'failed sign-in error does not leak onto Consent after opening Register',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/login');
        return http.Response(
          '{"code":"unauthenticated","message":"Login required"}',
          401,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email or password is incorrect.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);
    expect(find.text('Email or password is incorrect.'), findsNothing);
    expect(find.text('Could not create the account.'), findsNothing);
  });

  testWidgets(
      'failed register error does not leak onto Sign in after leaving Consent',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/register') {
          return http.Response(
            '{"code":"server_error","message":"Could not create the account."}',
            500,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I accept the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.text('Could not create the account.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('Could not create the account.'), findsNothing);
    expect(find.text('Email or password is incorrect.'), findsNothing);
  });

  testWidgets('Consent shows API field errors for validation failures',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/register');
        return http.Response(
          '{"code":"validation","message":"Validation failed","errors":{"email":["The email must be a valid email address."]}}',
          422,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I accept the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.text('The email must be a valid email address.'), findsOneWidget);
    expect(find.text('Could not create the account.'), findsNothing);
  });

  testWidgets('Consent keeps duplicate email as the generic register failure',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/register');
        return http.Response(
          '{"code":"validation","message":"Could not create the account.","errors":{"email":["Could not create the account."]}}',
          422,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I accept the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.text('Could not create the account.'), findsOneWidget);
    expect(find.textContaining('exists'), findsNothing);
    expect(find.textContaining('taken'), findsNothing);
  });

  testWidgets('Consent shows typed offline copy and keeps the register draft',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        throw http.ClientException('offline');
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I accept the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.text('No network connection.'), findsOneWidget);
    expect(find.text('Could not create the account.'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
  });

  testWidgets('Consent shows typed timeout copy', (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        throw TimeoutException('timed out');
      }),
    );
    await tester.pumpAndSettle();
    await _openRegister(tester);
    await _fillRegister(
      tester,
      password: 'password1',
      confirmation: 'password1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I accept the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Agree'));
    await tester.pumpAndSettle();
    expect(find.text('Request timed out.'), findsOneWidget);
    expect(find.text('Could not create the account.'), findsNothing);
  });

  testWidgets('launch restore with token opens Catalog and does not flash Register',
      (tester) async {
    await _pumpApp(
      tester,
      tokens: {'access_token': 'tok-1'},
      completedOnboarding: false,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/me') {
          await Future<void>.delayed(const Duration(milliseconds: 40));
          return http.Response(jsonEncode({'data': _userJson}), 200);
        }
        final catalog = _catalogStub(request);
        if (catalog != null) return catalog;
        fail('unexpected ${request.url.path}');
      }),
    );
    await tester.pump();
    expect(find.text('Register'), findsNothing);
    expect(find.text('Catalog'), findsNothing);
    expect(find.text('Foundation ready'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
    expect(find.text('Foundation ready'), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Register'), findsNothing);
  });

  testWidgets(
      'after onboarding sync clears the draft, unauthenticated relaunch opens auth gate',
      (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({});
    final db = AppDatabase.memory();
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') {
          return http.Response(
            jsonEncode({
              'data': {'token': 'tok-login', 'user': _userJson},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        if (request.url.path == '/api/v1/auth/logout') {
          return http.Response('{}', 200);
        }
        final catalog = _catalogStub(request);
        if (catalog != null) return catalog;
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        fail('unauthenticated relaunch must not call ${request.url.path}');
      }),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });

  testWidgets(
      'after onboarding sync, /me 401 relaunch opens auth gate not Discover',
      (tester) async {
    _disableAnimations(tester);
    FlutterSecureStorage.setMockInitialValues({});
    final db = AppDatabase.memory();
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') {
          return http.Response(
            jsonEncode({
              'data': {'token': 'tok-login', 'user': _userJson},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        final catalog = _catalogStub(request);
        if (catalog != null) return catalog;
        return http.Response('{}', 404);
      }),
    );
    await getIt<SaveOnboardingDraft>()(_completedDraft);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    FlutterSecureStorage.setMockInitialValues({'access_token': 'tok-login'});
    await configureDependencies(
      database: db,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/me');
        return http.Response(
          '{"code":"unauthenticated","message":"Login required"}',
          401,
        );
      }),
    );
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });

  testWidgets('Sign in opens Forgot password', (tester) async {
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('Forgot password success opens reset form with email', (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/forgot-password');
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    expect(find.text('If that email can be reset, we sent a token.'), findsOneWidget);
    expect(find.bySemanticsLabel('Token'), findsOneWidget);
  });

  testWidgets('Reset success opens Sign in', (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/forgot-password') {
          return http.Response('{"data":{"ok":true}}', 200);
        }
        expect(request.url.path, '/api/v1/auth/reset-password');
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Token'), 'plain-token');
    await tester.enterText(find.bySemanticsLabel('Password'), 'new-password');
    await tester.enterText(find.bySemanticsLabel('Confirm password'), 'new-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset password'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets(
      'failed reset error does not leak onto Forgot password after going back',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/forgot-password') {
          return http.Response('{"data":{"ok":true}}', 200);
        }
        expect(request.url.path, '/api/v1/auth/reset-password');
        return http.Response(
          '{"code":"server_error","message":"Could not reset the password."}',
          500,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Token'), 'plain-token');
    await tester.enterText(find.bySemanticsLabel('Password'), 'new-password');
    await tester.enterText(find.bySemanticsLabel('Confirm password'), 'new-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset password'));
    await tester.pumpAndSettle();
    expect(find.text('Could not reset the password.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Send'), findsOneWidget);
    expect(find.text('Could not reset the password.'), findsNothing);
  });

  testWidgets(
      'failed reset error does not leak onto Sign in after a failed sign-in',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') {
          return http.Response(
            '{"code":"unauthenticated","message":"Login required"}',
            401,
          );
        }
        if (request.url.path == '/api/v1/auth/forgot-password') {
          return http.Response('{"data":{"ok":true}}', 200);
        }
        expect(request.url.path, '/api/v1/auth/reset-password');
        return http.Response(
          '{"code":"server_error","message":"Could not reset the password."}',
          500,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email or password is incorrect.'), findsOneWidget);

    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Token'), 'plain-token');
    await tester.enterText(find.bySemanticsLabel('Password'), 'new-password');
    await tester.enterText(find.bySemanticsLabel('Confirm password'), 'new-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset password'));
    await tester.pumpAndSettle();
    expect(find.text('Could not reset the password.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('Could not reset the password.'), findsNothing);
  });

  testWidgets(
      'failed sign-in shows error icon and statusError in light and dark',
      (tester) async {
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        return http.Response(
          '{"code":"unauthenticated","message":"Login required"}',
          401,
        );
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final error = tester.widget<Text>(
      find.text('Email or password is incorrect.'),
    );
    expect(error.style?.color, TaragColors.light.statusError);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    final darkError = tester.widget<Text>(
      find.text('Email or password is incorrect.'),
    );
    expect(darkError.style?.color, TaragColors.dark.statusError);
  });

  testWidgets('Register and Consent do not overflow at 320x568 and 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(tester);
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Register'));
    await _openRegister(tester);
    expect(find.text('Create'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Location and summit evidence'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign in and Reset password do not overflow at 320x568 and 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Sign in'));
    await _openSignIn(tester);
    expect(find.text('Sign'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'ada@example.com');
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    expect(find.text('Reset'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Token'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign in submit shows a spinner while the request is in flight',
      (tester) async {
    final hold = Completer<void>();
    await _pumpApp(
      tester,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') {
          await hold.future;
          return http.Response(
            jsonEncode({
              'data': {'token': 'tok-login', 'user': _userJson},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          return http.Response('{"data":{"id":7}}', 200);
        }
        final catalog = _catalogStub(request);
        if (catalog != null) return catalog;
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpAndSettle();
    await _openSignIn(tester);
    await tester.enterText(find.bySemanticsLabel('Email'), 'ada@example.com');
    await tester.enterText(find.bySemanticsLabel('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
  });
}
