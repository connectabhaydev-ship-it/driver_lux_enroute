import 'package:meta/meta.dart';

/// Paths that `core/` must open without importing a feature (e.g. a
/// notification tap). The feature's screen uses the same constant.
@immutable
abstract final class RoutePaths {
  const RoutePaths._();

  /// Chat with one person: `ChatArgs` as `extra`, or [chatPeerIdQuery] /
  /// [chatNameQuery] in the query (a notification tap).
  static const String chat = '/chat';

  /// The Upcoming Rides tab (ride pushes open it).
  static const String upcomingRides = '/upcoming-rides';
  static const String chatPeerIdQuery = 'peerId';
  static const String chatNameQuery = 'name';

  /// Chat with [peerId] as a link (no `extra` needed).
  static String chatLink(String peerId, {String? name}) => Uri(
    path: chat,
    queryParameters: {
      chatPeerIdQuery: peerId,
      if (name != null && name.isNotEmpty) chatNameQuery: name,
    },
  ).toString();
}
