import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';

void main() {
  test('returns decoded json on 200', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        expect(request.headers['X-Request-Id'], isNotEmpty);
        return http.Response('{"data":{"app":"ok"}}', 200);
      }),
    );
    final json = await client.get('/api/v1/health');
    expect(json['data']['app'], 'ok');
  });

  test('maps timeout to Failure', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      timeout: const Duration(milliseconds: 1),
      httpClient: MockClient((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response('{}', 200);
      }),
    );
    expect(
      () => client.get('/api/v1/health'),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'timeout')),
    );
  });

  test('maps ClientException to offline Failure', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        throw http.ClientException('connection failed');
      }),
    );
    expect(
      () => client.get('/api/v1/health'),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'offline')),
    );
  });

  test('post sends auth token and idempotency key', () async {
    late http.Request captured;
    final client = ApiClient(
      baseUrl: 'http://example.test',
      readToken: () async => 'tok-1',
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );
    final json = await client.post(
      '/api/v1/check-ins/manual',
      body: {'destination_id': 'd1'},
      idempotencyKey: 'idem-1',
    );
    expect(json['data']['ok'], true);
    expect(captured.method, 'POST');
    expect(captured.headers['Authorization'], 'Bearer tok-1');
    expect(captured.headers['Idempotency-Key'], 'idem-1');
    expect(captured.headers['Content-Type'], contains('application/json'));
  });

  test('put and delete send method and path', () async {
    final methods = <String>[];
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        methods.add('${request.method} ${request.url.path}');
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );
    await client.put('/api/v1/me/saved-destinations/d1', idempotencyKey: 's1');
    await client.delete('/api/v1/me/saved-destinations/d1', idempotencyKey: 's2');
    expect(methods, [
      'PUT /api/v1/me/saved-destinations/d1',
      'DELETE /api/v1/me/saved-destinations/d1',
    ]);
  });

  test('maps 401 json to unauthenticated Failure', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        return http.Response(
          '{"code":"unauthenticated","message":"Login required","request_id":"req-1"}',
          401,
        );
      }),
    );
    expect(
      () => client.get('/api/v1/health'),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'unauthenticated')),
    );
  });

  test('get sends encoded query string', () async {
    late http.Request captured;
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response('{"data":[]}', 200);
      }),
    );
    await client.get(
      '/api/v1/destinations',
      query: {'cursor': 'a+b=c/d', 'limit': '20'},
    );
    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/v1/destinations');
    expect(captured.url.queryParameters['cursor'], 'a+b=c/d');
    expect(captured.url.queryParameters['limit'], '20');
    expect(captured.url.query, contains('cursor='));
  });

  test('maps 404 json to not_found Failure', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        return http.Response(
          '{"code":"not_found","message":"Not found","request_id":"r1"}',
          404,
        );
      }),
    );
    expect(
      () => client.get('/api/v1/destinations/missing'),
      throwsA(isA<Failure>().having((f) => f.code, 'code', 'not_found')),
    );
  });

  test('maps 422 errors onto Failure.fields', () async {
    final client = ApiClient(
      baseUrl: 'http://example.test',
      httpClient: MockClient((request) async {
        return http.Response(
          '{"code":"validation","message":"Validation failed","request_id":"req-2","errors":{"email":["Required"]}}',
          422,
        );
      }),
    );
    try {
      await client.post('/api/v1/auth/register', body: {'email': ''});
      fail('expected Failure');
    } on Failure catch (failure) {
      expect(failure.code, 'validation');
      expect(failure.fields['email'], ['Required']);
    }
  });
}
