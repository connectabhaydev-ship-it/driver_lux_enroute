import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import 'base_logger_service.dart';

/// Pretty console output via `package:logger`.
///
/// Silent in release builds: console logs there end up in logcat / device
/// logs and may leak data. Release errors go to a crash-reporting backend
/// once one is added (see `AppLogger.init`).
///
/// The only file allowed to import `package:logger` (enforced by
/// `test/architecture/no_raw_logging_test.dart`).
class ConsoleLoggerService implements BaseLoggerService {
  ConsoleLoggerService({
    LogLevel minLevel = LogLevel.debug,
    bool enabled = !kReleaseMode,
  }) : _logger = Logger(
         filter: ProductionFilter(),
         level: enabled ? _toLevel(minLevel) : Level.off,
         printer: PrettyPrinter(
           methodCount: 0,
           errorMethodCount: 8,
           noBoxingByDefault: true,
         ),
       );

  final Logger _logger;

  @override
  void log(
    LogLevel level,
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _logger.log(
      _toLevel(level),
      tag == null ? message : '[$tag] $message',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static Level _toLevel(LogLevel level) => switch (level) {
    LogLevel.debug => Level.debug,
    LogLevel.info => Level.info,
    LogLevel.warning => Level.warning,
    LogLevel.error => Level.error,
  };
}
