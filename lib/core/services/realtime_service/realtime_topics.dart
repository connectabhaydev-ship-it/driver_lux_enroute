import 'package:meta/meta.dart';

import '../../constants/realtime_constants.dart';

/// Builds topic strings (`lux/{env}/…`): one place for the topic contract.
@immutable
class RealtimeTopics {
  const RealtimeTopics(this.env);

  /// The server's `environment` (e.g. `dev`).
  final String env;

  String get _base => '${RealtimeConstants.topicRoot}/$env';

  /// The two ids sorted as plain strings and joined with `.`: the server and
  /// REST history use the same key.
  static String conversationId(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('.');
  }

  /// A conversation (both apps publish and subscribe; the server listens).
  String chat(String conversationId) =>
      '$_base/connection/chat/$conversationId';

  /// App foreground / background (`{ userId, isOnline }`).
  String get chatStatus => '$_base/status/chat';

  /// A driver's live location (driver publishes, retained).
  String driverLocation(String driverId) => '$_base/driverLocation/$driverId';

  /// A ride's state, published by the server (retained while open).
  String booking(String bookingId) => '$_base/booking/$bookingId';
}
