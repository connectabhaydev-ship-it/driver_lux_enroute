/// Log severity, lowest to highest.
enum LogLevel { debug, info, warning, error }

/// Logging backend. Implementations: [ConsoleLoggerService] (debug console),
/// later e.g. a crash-reporting backend. Never call this directly — use
/// `AppLogger`, which forwards to the configured backend(s).
abstract interface class BaseLoggerService {
  void log(
    LogLevel level,
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  });
}
