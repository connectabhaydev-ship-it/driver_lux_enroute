import 'package:meta/meta.dart';

/// Broker settings, built from `EnvironmentConfig` in DI. An empty [host] or
/// [topicEnv] turns realtime off: the app keeps working on REST.
@immutable
class RealtimeConfig {
  const RealtimeConfig({
    required this.host,
    required this.port,
    required this.topicEnv,
    this.useTls = false,
    this.username = '',
    this.password = '',
  });

  final String host;
  final int port;

  /// The server's `environment`: topics are `lux/{topicEnv}/…`.
  final String topicEnv;
  final bool useTls;

  /// The broker login shared by every client; never logged.
  final String username;
  final String password;

  bool get isEnabled => host.isNotEmpty && topicEnv.isNotEmpty;
}
