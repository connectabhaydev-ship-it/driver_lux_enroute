import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/constants/constants.dart';
import '../../../core/services/navigation_service/router.dart';
import 'args/chat_args.dart';
import 'screens/chat_screen.dart';
import 'screens/conversations_screen.dart';

/// Chat and the inbox, top-level routes (they cover the bottom nav).
/// Chat takes [ChatArgs] as `extra`, or the person's id and name in the
/// query (a notification tap, `RoutePaths.chatLink`); without either it
/// goes home.
@immutable
abstract final class ChatRoutes {
  const ChatRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: ChatScreen.routeName,
      redirect: (_, state) =>
          state.extra is ChatArgs ||
              state.uri.queryParameters[RoutePaths.chatPeerIdQuery] != null
          ? null
          : signedInHome,
      builder: (_, state) => ChatScreen(args: _args(state)),
    ),
    appRoute(
      path: ConversationsScreen.routeName,
      builder: (_, _) => const ConversationsScreen(),
    ),
  ];

  static ChatArgs _args(GoRouterState state) => switch (state.extra) {
    final ChatArgs args => args,
    _ => ChatArgs(
      peerId: state.uri.queryParameters[RoutePaths.chatPeerIdQuery]!,
      name: state.uri.queryParameters[RoutePaths.chatNameQuery],
    ),
  };
}
