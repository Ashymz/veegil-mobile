import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../error/api_exception.dart';
import 'api_logger.dart';

typedef TokenReader = Future<String?> Function();
typedef UnauthorizedHandler = Future<void> Function();

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenReader? tokenReader,
    this.onUnauthorized,
  }) : _http = httpClient ?? http.Client(),
       _tokenReader = tokenReader;

  final http.Client _http;
  TokenReader? _tokenReader;
  UnauthorizedHandler? onUnauthorized;

  void setTokenReader(TokenReader reader) => _tokenReader = reader;

  Uri _uri(String path, [Map<String, String>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${ApiConfig.baseUrl}$normalized').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) {
    return _send('GET', path, query: query, auth: auth);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    String? idempotencyKey,
  }) {
    return _send(
      'POST',
      path,
      body: body,
      auth: auth,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
    String? idempotencyKey,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (auth) {
      final token = await _tokenReader?.call();
      if (token == null || token.isEmpty) {
        throw const ApiException(
          message: 'You are not signed in. Please log in again.',
          statusCode: 401,
          code: 'NO_TOKEN',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }

    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey;
    }

    final uri = _uri(path, query);
    final started = DateTime.now();

    ApiLogger.request(
      method: method,
      uri: uri,
      headers: headers,
      body: body,
    );

    http.Response response;

    try {
      response = await _perform(method, uri, headers, body)
          .timeout(ApiConfig.receiveTimeout);
    } on TimeoutException catch (e, st) {
      ApiLogger.error(method: method, uri: uri, error: e, stackTrace: st);
      throw const ApiException(
        message: 'The server took too long to respond. Please try again.',
        code: 'TIMEOUT',
      );
    } on SocketException catch (e, st) {
      ApiLogger.error(method: method, uri: uri, error: e, stackTrace: st);
      throw const ApiException(
        message: 'No internet connection. Check your network and try again.',
        code: 'NETWORK_ERROR',
      );
    } on http.ClientException catch (e, st) {
      ApiLogger.error(method: method, uri: uri, error: e, stackTrace: st);
      throw ApiException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } on ApiException {
      rethrow;
    } catch (e, st) {
      ApiLogger.error(method: method, uri: uri, error: e, stackTrace: st);
      throw ApiException(
        message: 'Unexpected network error. Please try again.',
        code: 'NETWORK_ERROR',
      );
    }

    ApiLogger.response(
      method: method,
      uri: uri,
      statusCode: response.statusCode,
      headers: response.headers,
      body: response.body,
      elapsed: DateTime.now().difference(started),
    );

    return _decode(response);
  }

  /// Covers both connection and body read so a hung stream cannot leave the UI waiting forever.
  Future<http.Response> _perform(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) async {
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }
    final streamed = await _http.send(request);
    return http.Response.fromStream(streamed);
  }

  Future<Map<String, dynamic>> _decode(http.Response response) async {
    Map<String, dynamic> json;
    try {
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        json = decoded;
      } else {
        json = <String, dynamic>{
          'status': 'error',
          'message': 'Unexpected server response.',
          'data': decoded,
        };
      }
    } on FormatException {
      throw ApiException(
        message: 'Invalid response from server (${response.statusCode}).',
        statusCode: response.statusCode,
        code: 'INVALID_JSON',
      );
    }

    final status = json['status']?.toString();
    if (response.statusCode >= 200 && response.statusCode < 300 && status != 'error') {
      return json;
    }

    final rawMessage = json['message']?.toString();
    final code = json['code']?.toString();
    final requestId = json['requestId']?.toString();

    if (response.statusCode == 401) {
      await onUnauthorized?.call();
      throw ApiException(
        message: rawMessage?.isNotEmpty == true
            ? rawMessage!
            : 'Your session has expired. Please sign in again.',
        statusCode: 401,
        code: code ?? 'UNAUTHORIZED',
        requestId: requestId,
      );
    }

    throw ApiException(
      message: rawMessage ?? 'Request failed (${response.statusCode}).',
      statusCode: response.statusCode,
      code: code,
      requestId: requestId,
    );
  }

  void dispose() => _http.close();
}
