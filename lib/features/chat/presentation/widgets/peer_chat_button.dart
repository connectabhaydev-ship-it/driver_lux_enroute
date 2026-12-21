import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../args/chat_args.dart';
import '../bloc/peer_unread/peer_unread_cubit.dart';
import '../bloc/peer_unread/peer_unread_state.dart';
import '../screens/chat_screen.dart';
import 'chat_unread_badge.dart';

/// Round chat button that opens Chat with [args]' person and shows their
/// unread messages on its corner. It owns its [PeerUnreadCubit], so any
/// screen gets the badge just by placing the button: fetched once when the
/// screen opens, then raised by each new message (no call), paused while
/// the chat is open and cleared when it closes.
class PeerChatButton extends StatefulWidget {
  const PeerChatButton({
    required this.args,
    required this.semanticLabel,
    this.badgeKey,
    super.key,
  });

  final ChatArgs args;

  /// Screen-reader label and tooltip.
  final String semanticLabel;

  /// Widget key of the unread badge (Appium), per screen.
  final Key? badgeKey;

  @override
  State<PeerChatButton> createState() => _PeerChatButtonState();
}

class _PeerChatButtonState extends State<PeerChatButton> {
  late final PeerUnreadCubit _unread = getIt<PeerUnreadCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_unread.follow(widget.args.peerId));
  }

  @override
  void didUpdateWidget(PeerChatButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_unread.follow(widget.args.peerId));
  }

  @override
  void dispose() {
    unawaited(_unread.close());
    super.dispose();
  }

  Future<void> _open() async {
    _unread.chatOpened();
    await context.push<void>(ChatScreen.routeName, extra: widget.args);
    _unread.chatClosed();
  }

  @override
  Widget build(BuildContext context) => AppCircleButton(
    icon: UniversalImage(path: Assets.svgs.message.path),
    semanticLabel: widget.semanticLabel,
    badge: BlocSelector<PeerUnreadCubit, PeerUnreadState, int>(
      bloc: _unread,
      selector: (state) => state.count,
      builder: (_, count) =>
          ChatUnreadBadge(key: widget.badgeKey, count: count, compact: true),
    ),
    onTap: () => unawaited(_open()),
  );
}
