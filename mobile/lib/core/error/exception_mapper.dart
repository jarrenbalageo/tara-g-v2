import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tarag/core/error/failure.dart';

class HttpStatusException implements Exception {
  const HttpStatusException(this.statusCode, {this.message, this.requestId});

  final int statusCode;
  final String? message;
  final String? requestId;
}

Failure mapException(Object error) {
  if (error is TimeoutException) {
    return const Failure(code: 'timeout', message: 'Request timed out');
  }
  if (error is SocketException || error is http.ClientException) {
    return const Failure(code: 'offline', message: 'No network connection');
  }
  if (error is HttpStatusException) {
    return Failure(
      code: _codeForStatus(error.statusCode),
      message: error.message ?? 'Request failed',
      requestId: error.requestId,
    );
  }
  return const Failure(code: 'server_error', message: 'Something went wrong');
}

String _codeForStatus(int statusCode) {
  return switch (statusCode) {
    401 => 'unauthenticated',
    403 => 'forbidden',
    404 => 'not_found',
    422 => 'validation',
    429 => 'rate_limited',
    _ => 'server_error',
  };
}
