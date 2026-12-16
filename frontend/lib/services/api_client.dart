import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
      : _client = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  static const Duration _timeout = Duration(seconds: 15);

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Uri _buildUri(String path, [Map<String, String?>? queryParams]) {
    final cleanParams = <String, String>{};
    if (queryParams != null) {
      queryParams.forEach((key, value) {
        if (value != null && value.trim().isNotEmpty) {
          cleanParams[key] = value.trim();
        }
      });
    }
    return Uri.parse('$_baseUrl$path').replace(
      queryParameters: cleanParams.isEmpty ? null : cleanParams,
    );
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String?>? queryParams,
  }) async {
    return _send(
      () => _client.get(_buildUri(path, queryParams), headers: _headers()),
    );
  }

  Future<dynamic> post(String path, {Object? body}) async {
    return _send(
      () => _client.post(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    return _send(
      () => _client.patch(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<dynamic> put(String path, {Object? body}) async {
    return _send(
      () => _client.put(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<void> delete(String path) async {
    await _send(
      () => _client.delete(_buildUri(path), headers: _headers()),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn().timeout(_timeout);
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        message: 'Unable to reach the LedgerFlow server. Check your connection.',
        isNetworkError: true,
      );
    } on TimeoutException {
      throw const ApiException(
        message: 'Request timed out. Please try again.',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        isNetworkError: true,
      );
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode == 204 || response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }
    }

    dynamic decoded;
    try {
      decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String message = 'Something went wrong (HTTP ${response.statusCode})';
    if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
      message = decoded['detail'].toString();
    }

    throw ApiException(
      message: message,
      statusCode: response.statusCode,
    );
  }
}
