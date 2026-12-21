import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'package:moneymap_mobile/core/config/api_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiClient {
  static const Duration defaultTimeout = Duration(seconds: 35);
  static const Duration fastTimeout = Duration(seconds: 15);
  static const List<String> _fallbackBaseUrls = [
    'https://moneymap-api-mhxf.onrender.com/api/v1',
    'https://moneymap-web.onrender.com/api/v1',
    'http://127.0.0.1:8000/api/v1',
    'http://10.0.2.2:8000/api/v1',
  ];

  final http.Client _http;
  String _baseUrl;

  ApiClient({http.Client? httpClient, String? baseUrl})
      : _http = httpClient ?? http.Client(),
        _baseUrl = _normalizeBaseUrl(baseUrl ?? ApiConfig.baseUrl);

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    _baseUrl = _normalizeBaseUrl(value);
  }

  static String _normalizeBaseUrl(String raw) =>
      raw.trim().replaceAll(RegExp(r'/$'), '');

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
    Duration timeout = defaultTimeout,
  }) async {
    final response = await _send(
      (root) => _http.post(
        Uri.parse('$root$path'),
        headers: _headers(accessToken: accessToken),
        body: body != null ? jsonEncode(body) : null,
      ),
      timeout: timeout,
    );
    return _decodeResponse(response) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    String? accessToken,
    Duration timeout = defaultTimeout,
  }) async {
    final response = await _send(
      (root) => _http.get(
        Uri.parse('$root$path'),
        headers: _headers(accessToken: accessToken),
      ),
      timeout: timeout,
    );
    return _decodeResponse(response) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getJsonList(
    String path, {
    String? accessToken,
    Duration timeout = defaultTimeout,
  }) async {
    final response = await _send(
      (root) => _http.get(
        Uri.parse('$root$path'),
        headers: _headers(accessToken: accessToken),
      ),
      timeout: timeout,
    );
    return _decodeResponse(response) as List<dynamic>;
  }

  Future<http.Response> _send(
    Future<http.Response> Function(String rootUrl) request, {
    required Duration timeout,
  }) async {
    try {
      return await request(_baseUrl).timeout(timeout);
    } on TimeoutException {
      return _retryFallbacks(
        request,
        initialError: ApiException(
          408,
          'Connection timed out ($_baseUrl). Check that the backend is running and reachable from your phone.',
        ),
      );
    } on SocketException catch (err) {
      return _retryFallbacks(
        request,
        initialError: ApiException(
          503,
          'Cannot reach server ($_baseUrl): ${err.message}',
        ),
      );
    } on http.ClientException catch (err) {
      return _retryFallbacks(
        request,
        initialError: ApiException(
          503,
          'Network error ($_baseUrl): ${err.message}',
        ),
      );
    }
  }

  Future<http.Response> _retryFallbacks(
    Future<http.Response> Function(String rootUrl) request, {
    required ApiException initialError,
  }) async {
    for (final candidate in _fallbackBaseUrls) {
      if (candidate == _baseUrl) continue;
      try {
        final response = await request(candidate).timeout(const Duration(seconds: 3));
        _baseUrl = candidate;
        return response;
      } catch (_) {
        // Try next candidate
      }
    }
    throw initialError;
  }

  Map<String, String> _headers({String? accessToken}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (accessToken != null && accessToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $accessToken';
    }
    return headers;
  }

  dynamic _decodeResponse(http.Response response) {
    final dynamic decoded =
        response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String detail = 'Request failed (${response.statusCode})';
    if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
      detail = decoded['detail'].toString();
    }
    throw ApiException(response.statusCode, detail);
  }
}
