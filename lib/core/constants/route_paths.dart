import 'package:meta/meta.dart';

import '../enums/trip_history_tab.dart';

/// Paths that `core/` must open without importing a feature (e.g. a
/// notification tap). The feature's screen uses the same constant.
@immutable
abstract final class RoutePaths {
  const RoutePaths._();

  /// Chat with one person: `ChatArgs` as `extra`, or [chatPeerIdQuery] /
  /// [chatNameQuery] in the query (a notification tap).
  static const String chat = '/chat';

  /// The History tab; [historyTabQuery] picks the list it shows.
  static const String history = '/history';
  static const String historyTabQuery = 'tab';

  /// History on [tab].
  static String historyTab(TripHistoryTab tab) => Uri(
    path: history,
    queryParameters: {historyTabQuery: tab.name},
  ).toString();

  /// The driver's upcoming rides and offers (ride pushes open them).
  static String get upcomingRides => historyTab(TripHistoryTab.upcoming);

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
