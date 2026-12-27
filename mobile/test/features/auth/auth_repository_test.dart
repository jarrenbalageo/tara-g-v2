import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tarag/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late OnboardingRepositoryImpl onboarding;
  late SecureTokenStore tokens;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase.memory();
    onboarding = OnboardingRepositoryImpl(OnboardingLocalDataSource(db));
    tokens = SecureTokenStore();
  });

  tearDown(() => db.close());

  AuthRepositoryImpl repoWith(MockClient client) {
    return AuthRepositoryImpl(
      remote: AuthRemoteDataSource(
        ApiClient(baseUrl: 'http://example.test', httpClient: client),
      ),
      tokens: tokens,
      onboarding: onboarding,
    );
  }

  const userJson = {
    'id': 7,
    'email': 'ada@example.com',
    'display_name': 'Ada',
    'home_region': 'CAR',
    'email_verified_at': null,
  };

  test('restore returns null when token is empty', () async {
    final repo = repoWith(
      MockClient((request) async => fail('restore must not call /me')),
    );
    expect(await repo.restore(), isNull);
  });

  test('restore clears token and returns null on unauthenticated', () async {
    await tokens.write('stale');
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/me');
        return http.Response(
          '{"code":"unauthenticated","message":"Login required"}',
          401,
        );
      }),
    );
    expect(await repo.restore(), isNull);
    expect(await tokens.read(), isNull);
  });

  test('restore returns cached session when offline', () async {
    await tokens.write('tok-1');
    final repo = repoWith(
      MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );
    final session = await repo.restore();
    expect(session, isNotNull);
    expect(session!.cached, isTrue);
    expect(await tokens.read(), 'tok-1');
  });

  test('restore returns cached session when timeout', () async {
    await tokens.write('tok-1');
    final repo = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(
        ApiClient(
          baseUrl: 'http://example.test',
          timeout: const Duration(milliseconds: 1),
          httpClient: MockClient((request) async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return http.Response('{}', 200);
          }),
        ),
      ),
      tokens: tokens,
      onboarding: onboarding,
    );
    final session = await repo.restore();
    expect(session, isNotNull);
    expect(session!.cached, isTrue);
    expect(await tokens.read(), 'tok-1');
  });

  test('restore returns cached session when /me returns 500', () async {
    await tokens.write('tok-1');
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/me');
        return http.Response(
          '{"code":"server_error","message":"Server error"}',
          500,
        );
      }),
    );
    final session = await repo.restore();
    expect(session, isNotNull);
    expect(session!.cached, isTrue);
    expect(await tokens.read(), 'tok-1');
  });

  test('register writes token and maps snake_case user', () async {
    late Map<String, dynamic> body;
    final repo = repoWith(
      MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/auth/register');
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {'token': 'tok-reg', 'user': userJson},
          }),
          201,
        );
      }),
    );
    final session = await repo.register(
      displayName: 'Ada',
      email: 'ada@example.com',
      password: 'password1',
      passwordConfirmation: 'password1',
      locationEvidenceConsent: true,
      termsAccepted: true,
      termsVersion: '2026-12-26',
      onboarding: {
        'categories': ['peak'],
        'difficulties': ['major'],
        'home_region': 'CAR',
      },
    );
    expect(body['display_name'], 'Ada');
    expect(body['password_confirmation'], 'password1');
    expect(body['location_evidence_consent'], true);
    expect(body['terms_accepted'], true);
    expect(body['terms_version'], '2026-12-26');
    expect(body['onboarding']['home_region'], 'CAR');
    expect(session.id, '7');
    expect(session.email, 'ada@example.com');
    expect(session.displayName, 'Ada');
    expect(session.homeRegion, 'CAR');
    expect(await tokens.read(), 'tok-reg');
  });

  test('signOut clears token even when logout fails', () async {
    await tokens.write('tok-1');
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/logout');
        return http.Response(
          '{"code":"server_error","message":"Server error"}',
          500,
        );
      }),
    );
    await repo.signOut();
    expect(await tokens.read(), isNull);
  });

  test('syncOnboarding with no draft row does not PUT and does not throw', () async {
    expect(await onboarding.hasDraft(), isFalse);
    final repo = repoWith(
      MockClient((request) async {
        fail('syncOnboarding must not PUT when no draft row exists');
      }),
    );
    await repo.syncOnboarding();
    expect(await onboarding.hasDraft(), isFalse);
  });

  test('syncOnboarding clears draft only after successful put', () async {
    await onboarding.save(
      const OnboardingDraft(
        currentStep: 4,
        categories: ['peak'],
        difficulties: ['major'],
        homeRegion: 'CAR',
        completedLocally: true,
      ),
    );
    var putOk = false;
    final repo = repoWith(
      MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/v1/me/onboarding');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['categories'], ['peak']);
        expect(body['difficulties'], ['major']);
        expect(body['home_region'], 'CAR');
        if (!putOk) {
          return http.Response(
            '{"code":"server_error","message":"Server error"}',
            500,
          );
        }
        return http.Response('{"data":{"id":7}}', 200);
      }),
    );
    await expectLater(repo.syncOnboarding(), throwsA(isA<Failure>()));
    expect((await onboarding.load()).categories, ['peak']);
    putOk = true;
    await repo.syncOnboarding();
    final cleared = await onboarding.load();
    expect(cleared.categories, isEmpty);
    expect(cleared.homeRegion, isNull);
  });

  test('requestPasswordReset posts email and does not store a token', () async {
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/forgot-password');
        expect(jsonDecode(request.body)['email'], 'ada@example.com');
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );

    await repo.requestPasswordReset('ada@example.com');
    expect(await tokens.read(), isNull);
  });

  test('resetPassword posts token and password and does not store a token', () async {
    final repo = repoWith(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/reset-password');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['token'], 'plain-token');
        expect(body['password'], 'new-password');
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );

    await repo.resetPassword(
      email: 'ada@example.com',
      token: 'plain-token',
      password: 'new-password',
      passwordConfirmation: 'new-password',
    );
    expect(await tokens.read(), isNull);
  });
}
