import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';

void main() {
  test('maps timeout to timeout failure', () {
    final failure = mapException(TimeoutException('slow'));
    expect(failure, isA<Failure>());
    expect(failure.code, 'timeout');
  });

  test('maps socket errors to offline failure', () {
    final failure = mapException(const SocketException('offline'));
    expect(failure, isA<Failure>());
    expect(failure.code, 'offline');
  });

  test('maps http ClientException to offline failure', () {
    final failure = mapException(http.ClientException('connection failed'));
    expect(failure, isA<Failure>());
    expect(failure.code, 'offline');
  });

  test('maps HTTP 401 to unauthenticated failure', () {
    final failure = mapException(const HttpStatusException(401));
    expect(failure, isA<Failure>());
    expect(failure.code, 'unauthenticated');
  });

  test('maps HTTP 403 to forbidden failure', () {
    final failure = mapException(const HttpStatusException(403));
    expect(failure, isA<Failure>());
    expect(failure.code, 'forbidden');
  });

  test('maps HTTP 422 to validation failure', () {
    final failure = mapException(const HttpStatusException(422));
    expect(failure, isA<Failure>());
    expect(failure.code, 'validation');
  });

  test('maps HTTP 429 to rate_limited failure', () {
    final failure = mapException(const HttpStatusException(429));
    expect(failure, isA<Failure>());
    expect(failure.code, 'rate_limited');
  });

  test('maps unknown errors to server_error failure', () {
    final failure = mapException(Exception('boom'));
    expect(failure, isA<Failure>());
    expect(failure.code, 'server_error');
  });
}
