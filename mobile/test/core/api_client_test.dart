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
}
