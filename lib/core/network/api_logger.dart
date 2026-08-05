import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Pretty, structured HTTP logs for the debug console / `flutter run` terminal.
abstract final class ApiLogger {
  static const _bar = '══════════════════════════════════════════════════════════';

  static void request({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    Object? body,
  }) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('')
      ..writeln('╔$_bar')
      ..writeln('║  →  REQUEST')
      ..writeln('╠$_bar')
      ..writeln('║  $method  $uri')
      ..writeln('║')
      ..writeln('║  Headers');
    _writeHeaders(buffer, headers);
    buffer.writeln('║');
    buffer.writeln('║  Body');
    for (final line in _bodyLines(body)) {
      buffer.writeln('║    $line');
    }
    buffer.writeln('╚$_bar');
    debugPrint(buffer.toString());
  }

  static void response({
    required String method,
    required Uri uri,
    required int statusCode,
    required Map<String, String> headers,
    required String body,
    required Duration elapsed,
  }) {
    if (!kDebugMode) return;
    final ok = statusCode >= 200 && statusCode < 300;
    final buffer = StringBuffer()
      ..writeln('')
      ..writeln('╔$_bar')
      ..writeln('║  ${ok ? '✓' : '✗'}  RESPONSE')
      ..writeln('╠$_bar')
      ..writeln('║  $method  $uri')
      ..writeln('║  Status   $statusCode')
      ..writeln('║  Elapsed  ${elapsed.inMilliseconds} ms')
      ..writeln('║')
      ..writeln('║  Headers');
    _writeHeaders(buffer, headers);
    buffer.writeln('║');
    buffer.writeln('║  Body');
    for (final line in _bodyLines(body)) {
      buffer.writeln('║    $line');
    }
    buffer.writeln('╚$_bar');
    debugPrint(buffer.toString());
  }

  static void error({
    required String method,
    required Uri uri,
    required Object error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('')
      ..writeln('╔$_bar')
      ..writeln('║  ✗  NETWORK ERROR')
      ..writeln('╠$_bar')
      ..writeln('║  $method  $uri')
      ..writeln('║  Error    $error');
    if (stackTrace != null) {
      buffer.writeln('║  Stack');
      for (final line in stackTrace.toString().split('\n').take(8)) {
        if (line.trim().isEmpty) continue;
        buffer.writeln('║    $line');
      }
    }
    buffer.writeln('╚$_bar');
    debugPrint(buffer.toString());
  }

  static void _writeHeaders(StringBuffer buffer, Map<String, String> headers) {
    if (headers.isEmpty) {
      buffer.writeln('║    (none)');
      return;
    }
    final keys = headers.keys.toList()..sort();
    for (final key in keys) {
      buffer.writeln('║    $key: ${_maskHeader(key, headers[key] ?? '')}');
    }
  }

  static String _maskHeader(String key, String value) {
    if (key.toLowerCase() == 'authorization' && value.length > 20) {
      final prefix = value.substring(0, 12);
      final suffix = value.substring(value.length - 6);
      return '$prefix…$suffix';
    }
    return value;
  }

  static Iterable<String> _bodyLines(Object? body) {
    if (body == null) return const ['(empty)'];
    try {
      final Object? decoded = body is String
          ? (body.isEmpty ? null : jsonDecode(body))
          : body;
      if (decoded == null) return const ['(empty)'];
      const encoder = JsonEncoder.withIndent('  ');
      final pretty = encoder.convert(decoded);
      return pretty.split('\n');
    } catch (_) {
      final raw = body.toString();
      if (raw.isEmpty) return const ['(empty)'];
      return raw.split('\n');
    }
  }
}
