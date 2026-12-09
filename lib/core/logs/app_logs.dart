import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// The single logging facade.
///
/// Features never call `print`/`debugPrint` directly. Debug and info
/// are silent in release builds; warning and error always surface.
/// Messages are redacted before logging: emails and long token-like
/// strings never reach the console.
abstract final class AppLogs {
  static void debug(String message) {
    if (kDebugMode) developer.log(_redact(message), name: 'debug');
  }

  static void info(String message) {
    if (kDebugMode) developer.log(_redact(message), name: 'info');
  }

  static void warning(String message) =>
      developer.log(_redact(message), name: 'warning', level: 900);

  static void error(String message, [Object? error]) => developer.log(
        '${_redact(message)}${error == null ? '' : ': ${_redact(error.toString())}'}',
        name: 'error',
        level: 1000,
      );

  static final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
  static final RegExp _token = RegExp(r'[A-Za-z0-9_-]{32,}');

  static String _redact(String input) =>
      input.replaceAll(_email, '<email>').replaceAll(_token, '<redacted>');
}
