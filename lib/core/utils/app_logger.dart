import 'package:flutter/foundation.dart';

/// Offline safe logger that never performs network calls
class AppLogger {
  AppLogger._();

  static void d(String message, [String? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('[DEBUG] $prefix$message');
    }
  }

  static void i(String message, [String? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('[INFO] $prefix$message');
    }
  }

  static void w(String message, [String? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('[WARN] $prefix$message');
    }
  }

  static void e(String message, [Object? error, StackTrace? stackTrace, String? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('[ERROR] $prefix$message');
      if (error != null) debugPrint('Detail: $error');
      if (stackTrace != null) debugPrint('StackTrace:\n$stackTrace');
    }
  }
}
