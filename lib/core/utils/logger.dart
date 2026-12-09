import 'dart:developer' as developer;

import '../config/env.dart';

abstract final class AppLogger {
  static void d(String message, {String tag = 'APP'}) {
    if (!Env.current.enableLog) return;
    developer.log(message, name: tag);
  }

  static void e(String message, {Object? error, StackTrace? stackTrace, String tag = 'APP'}) {
    developer.log(message, name: tag, error: error, stackTrace: stackTrace, level: 1000);
  }
}
