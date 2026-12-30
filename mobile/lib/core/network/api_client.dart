import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    this.readToken,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final Future<String?> Function()? readToken;
  final http.Client _http;

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) {
    final uriPath = query == null || query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
    return _send('GET', uriPath);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) {
    return _send('POST', path, body: body, idempotencyKey: idempotencyKey);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) {
    return _send('PUT', path, body: body, idempotencyKey: idempotencyKey);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send('PATCH', path, body: body);
  }

  Future<Map<String, dynamic>> delete(String path, {String? idempotencyKey}) {
    return _send('DELETE', path, idempotencyKey: idempotencyKey);
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    String? fileField,
    String? fileName,
    List<int>? fileBytes,
  }) async {
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'))
        ..headers['Accept'] = 'application/json'
        ..headers['X-Request-Id'] = requestId
        ..fields.addAll(fields);
      final token = await readToken?.call();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      if (fileField != null && fileBytes != null && fileName != null) {
        request.files.add(
          http.MultipartFile.fromBytes(fileField, fileBytes, filename: fileName),
        );
      }
      final streamed = await _http.send(request).timeout(timeout * 4);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode >= 400) {
        throw _failureFromError(response, requestId);
      }
      if (response.body.isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{'data': decoded};
    } on Failure {
      rethrow;
    } catch (error) {
      throw mapException(error);
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) async {
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    try {
      final headers = <String, String>{
        'Accept': 'application/json',
        'X-Request-Id': requestId,
      };
      final token = await readToken?.call();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
        headers['Idempotency-Key'] = idempotencyKey;
      }
      if (body != null) {
        headers['Content-Type'] = 'application/json';
      }

      final uri = Uri.parse('$baseUrl$path');
      final encoded = body == null ? null : jsonEncode(body);
      final response = await _dispatch(
        method,
        uri,
        headers,
        encoded,
      ).timeout(timeout);
      if (response.statusCode >= 400) {
        throw _failureFromError(response, requestId);
      }
      if (response.body.isEmpty) {
        return <String, dynamic>{};
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (error) {
      if (error is Failure) rethrow;
      throw mapException(error);
    }
  }

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    String? body,
  ) {
    return switch (method) {
      'GET' => _http.get(uri, headers: headers),
      'POST' => _http.post(uri, headers: headers, body: body),
      'PUT' => _http.put(uri, headers: headers, body: body),
      'DELETE' => _http.delete(uri, headers: headers),
      'PATCH' => _http.patch(uri, headers: headers, body: body),
      _ => throw ArgumentError.value(method, 'method'),
    };
  }

  Failure _failureFromError(http.Response response, String requestId) {
    final body = _tryJsonMap(response.body);
    final code = body?['code'];
    final message = body?['message'] as String?;
    final bodyRequestId = body?['request_id'] as String? ?? requestId;
    final fields = _parseFields(body?['errors']);
    if (code is String && _allowedCodes.contains(code)) {
      return Failure(
        code: code,
        message: message ?? 'Request failed',
        requestId: bodyRequestId,
        fields: fields,
      );
    }
    final mapped = mapException(
      HttpStatusException(
        response.statusCode,
        message: message,
        requestId: bodyRequestId,
      ),
    );
    return Failure(
      code: mapped.code,
      message: mapped.message,
      requestId: mapped.requestId,
      fields: fields,
    );
  }

  Map<String, List<String>> _parseFields(Object? raw) {
    if (raw is! Map) return const {};
    final fields = <String, List<String>>{};
    raw.forEach((key, value) {
      if (key is! String) return;
      if (value is List) {
        fields[key] = [for (final item in value) item.toString()];
      } else if (value is String) {
        fields[key] = [value];
      }
    });
    return fields;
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
  'not_found',
  'server_error',
  'room_full',
  'room_locked',
  'room_cancelled',
  'already_completed',
  'invalid_transition',
  'invalid_invite',
  'invite_expired',
  'host_cannot_leave',
  'addon_full',
};
