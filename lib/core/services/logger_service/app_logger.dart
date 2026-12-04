import 'package:meta/meta.dart';

import 'base_logger_service.dart';
import 'console_logger_service.dart';

/// The app's single logging entry point. Use it everywhere instead of
/// `print`, `debugPrint`, `dart:developer` `log` or `package:logger`.
///
/// ```dart
/// AppLogger.debug('Fetched ${items.length} bookings', tag: 'Booking');
/// AppLogger.error('Payment failed', error: e, stackTrace: s);
/// ```
///
/// Static (not resolved from GetIt) so it works before DI is set up —
/// in `bootstrap.dart`, the bloc observer and global error handlers.
@immutable
abstract final class AppLogger {
  const AppLogger._();

  static List<BaseLoggerService> _backends = [ConsoleLoggerService()];

  /// Replaces the backends, e.g. `[ConsoleLoggerService(), CrashlyticsLoggerService()]`.
  /// Call once in `bootstrap.dart`, or in tests to capture / silence logs.
  static void init(List<BaseLoggerService> backends) =>
      _backends = List.unmodifiable(backends);

  static void debug(Object? message, {String? tag}) =>
      _log(LogLevel.debug, message, tag: tag);

  static void info(Object? message, {String? tag}) =>
      _log(LogLevel.info, message, tag: tag);

  static void warning(
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) => _log(
    LogLevel.warning,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );

  static void error(
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) => _log(
    LogLevel.error,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );

  static void _log(
    LogLevel level,
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    for (final backend in _backends) {
      backend.log(
        level,
        message,
        tag: tag,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
