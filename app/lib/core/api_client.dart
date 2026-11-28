import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error raised for any failed API call. [code] is the backend's error code
/// (e.g. VALIDATION_FAILED, SLOT_FULL) or NETWORK when the server is unreachable.
class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message,
      [this.fields = const {}]);

  final int statusCode;
  final String code;
  final String message;
  final Map<String, String> fields;

  @override
  String toString() => message;
}

typedef TokenProvider = Future<String?> Function();

/// Thin JSON wrapper around package:http. All screens talk to the backend
/// through repositories that use this class, so tests can swap the
/// http.Client for a MockClient.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    TokenProvider? tokenProvider,
    this.timeout = const Duration(seconds: 15),
  })  : _http = httpClient ?? http.Client(),
        _tokenProvider = tokenProvider;

  final String baseUrl;
  final http.Client _http;
  final TokenProvider? _tokenProvider;
  final Duration timeout;

  Future<Map<String, dynamic>> get(String path,
          {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path,
          {Map<String, dynamic>? body}) =>
      _send('POST', path, body: body ?? const {});

  Future<Map<String, dynamic>> _send(String method, String path,
      {Map<String, String>? query, Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    final token = await _tokenProvider?.call();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response =
          await http.Response.fromStream(await _http.send(request).timeout(timeout));
    } on TimeoutException {
      throw ApiException(0, 'NETWORK', 'The server took too long to answer.');
    } on http.ClientException {
      throw ApiException(
          0, 'NETWORK', 'Cannot reach the HealthFinder server. Check your connection.');
    }

    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      final error = (decoded['error'] as Map<String, dynamic>?) ?? const {};
      throw ApiException(
        response.statusCode,
        error['code'] as String? ?? 'HTTP_${response.statusCode}',
        error['message'] as String? ?? 'Request failed.',
        (error['fields'] as Map<String, dynamic>? ?? const {})
            .map((k, v) => MapEntry(k, v.toString())),
      );
    }
    return decoded;
  }
}
