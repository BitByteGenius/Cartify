import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class TLoggerHelper {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(),
    level: kDebugMode ? Level.debug : Level.off,
  );

  static void debug(String message) {
    if (kDebugMode) {
      _logger.d(message);
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      _logger.i(message);
    }
  }

  static void warning(String message) {
    if (kDebugMode) {
      _logger.w(message);
    }
  }

  static void error(String message, [dynamic error]) {
    if (kDebugMode) {
      _logger.e(
        message,
        error: error,
        stackTrace: StackTrace.current,
      );
    }
  }
}
