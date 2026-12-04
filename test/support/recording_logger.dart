import 'package:driver_lux_enroute/core/services/logger_service/logger_service.dart';

/// Captures log calls. Use with `AppLogger.init([logger])`.
class RecordingLogger implements BaseLoggerService {
  final List<({LogLevel level, String message, String? tag})> entries = [];

  String get allText => entries.map((e) => e.message).join('\n');

  @override
  void log(
    LogLevel level,
    Object? message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    entries.add((level: level, message: '$message', tag: tag));
  }
}
