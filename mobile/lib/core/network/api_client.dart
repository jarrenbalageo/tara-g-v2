import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _http;

  Future<Map<String, dynamic>> get(String path) async {
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    try {
      final response = await _http
          .get(
            Uri.parse('$baseUrl$path'),
            headers: {'Accept': 'application/json', 'X-Request-Id': requestId},
          )
          .timeout(timeout);
      if (response.statusCode >= 400) {
        throw _failureFromError(response, requestId);
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (error) {
      if (error is Failure) rethrow;
      throw mapException(error);
    }
  }

  Failure _failureFromError(http.Response response, String requestId) {
    final body = _tryJsonMap(response.body);
    final code = body?['code'];
    final message = body?['message'] as String?;
    final bodyRequestId = body?['request_id'] as String? ?? requestId;
    if (code is String && _allowedCodes.contains(code)) {
      return Failure(
        code: code,
        message: message ?? 'Request failed',
        requestId: bodyRequestId,
      );
    }
    return mapException(
      HttpStatusException(
        response.statusCode,
        message: message,
        requestId: bodyRequestId,
      ),
    );
  }

  Map<String, dynamic>? _tryJsonMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}

const _allowedCodes = {
  'offline',
  'timeout',
  'unauthenticated',
  'forbidden',
  'validation',
  'rate_limited',
  'server_error',
};
