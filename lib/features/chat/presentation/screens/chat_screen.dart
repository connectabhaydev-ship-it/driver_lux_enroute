import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/mixins/mixins.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/chat_message.dart';
import '../args/chat_args.dart';
import '../bloc/chat/chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_empty_state.dart';

/// Chat with one person (Chat design): their name (and car / "Online") in
/// the app bar, messages newest at the bottom with day dividers, the
/// composer pinned below. No messages: "No Conversations Yet!". Scrolling
/// up loads older history.
class ChatScreen extends StatelessWidget {
  const ChatScreen({required this.args, super.key});

  final ChatArgs args;

  static const String routeName = RoutePaths.chat;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<ChatCubit>(param1: args.peerId);
      unawaited(cubit.open());
      return cubit;
    },
    child: _ChatView(args: args),
  );
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.args});

  final ChatArgs args;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> with InfiniteScrollMixin {
  final _scrollController = ScrollController();
  final _messageController = TextEditingController();
  final _messageFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ChatCubit>();
    // The list is reversed: its end is the oldest message.
    attachScrollListener(
      scrollController: _scrollController,
      isLoading: () => cubit.state.isBusy,
      canFetchMore: () => cubit.state.hasMore,
      onFetch: cubit.loadMore,
    );
  }

  @override
  void dispose() {
    detachScrollListener(_scrollController);
    _scrollController.dispose();
    _messageController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  void _send(String text) {
    context.read<ChatCubit>().send(text);
    // Our message shows at the bottom.
    _scrollToNewest();
  }

  /// Camera or gallery (the picker asks), then crop; sent as a photo.
  Future<void> _pickImage() async {
    context.unfocus();
    final cubit = context.read<ChatCubit>();
    final picked = await getIt<BaseFilePickerService>().pickImage();
    if (picked == null) return;
    _scrollToNewest();
    await cubit.sendImage(picked.path);
  }

  void _scrollToNewest() {
    if (!_scrollController.hasClients) return;
    unawaited(
      _scrollController.animateTo(
        0,
        duration: AppMotion.normal,
        curve: AppMotion.standard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatCubit, ChatState>(
      listenWhen: (a, b) =>
          b.errorMessage != null && a.errorMessage != b.errorMessage,
      listener: (_, state) =>
          alertService.showErrorMessage(state.errorMessage!),
      child: AppScaffold(
        key: ChatWidgetKeys.page,
        // Unpadded: the list scrolls up to the app bar instead of being
        // clipped by the top/bottom gap; list and composer pad themselves.
        padded: false,
        appBar: _ChatAppBar(args: widget.args),
        body: Column(
          children: [
            Expanded(
              child: _Messages(
                scrollController: _scrollController,
                avatarUrl: widget.args.imageUrl,
              ),
            ),
            AppSpacing.vGapSm,
            ChatComposer(
              controller: _messageController,
              focusNode: _messageFocus,
              onSend: _send,
              onAttach: _pickImage,
            ).withPadding(AppSpacing.screen),
            AppSpacing.vGapSm,
          ],
        ),
      ),
    );
  }
}

/// Their name, and the given subtitle or "Online" while they're in the chat.
class _ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ChatAppBar({required this.args});

  final ChatArgs args;

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBarHeight);

  @override
  Widget build(BuildContext context) =>
      BlocSelector<ChatCubit, ChatState, bool>(
        selector: (state) => state.peerOnline,
        builder: (context, online) => AppAppBar(
          key: ChatWidgetKeys.appBar,
          title: args.name ?? AppStrings.emptyValue,
          subtitle: args.subtitle ?? (online ? context.l10n.kOnline : null),
        ),
      );
}

/// The message list, or the empty state / first-load skeleton.
class _Messages extends StatelessWidget {
  const _Messages({required this.scrollController, this.avatarUrl});

  /// Screen gutter on the sides, a small gap at the ends of the list.
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.screenHorizontal,
    vertical: AppSpacing.sm,
  );

  final ScrollController scrollController;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) => BlocBuilder<ChatCubit, ChatState>(
    buildWhen: (a, b) =>
        a.messages != b.messages || a.loadingMore != b.loadingMore,
    builder: (context, state) {
      final messages = state.messages;
      // The list is reversed (bottom-anchored), so a fading skeleton would
      // sit over the bubbles: swap at once.
      return SkeletonSwitcher(
        loading: messages == null,
        fade: false,
        skeleton: const _Skeleton(),
        child: _list(context, messages ?? const [], state.loadingMore),
      );
    },
  );

  Widget _list(
    BuildContext context,
    List<ChatMessage> messages,
    bool loadingMore,
  ) {
    if (messages.isEmpty) {
      return const ChatEmptyState(key: ChatWidgetKeys.emptyState);
    }
    final rows = _rows(messages);
    final cubit = context.read<ChatCubit>();
    return ListView.builder(
      key: ChatWidgetKeys.messageList,
      controller: scrollController,
      reverse: true,
      padding: padding,
      itemCount: rows.length + (loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == rows.length) return const _SkeletonBubble();
        return switch (rows[index]) {
          (message: final ChatMessage message, day: _) => ChatBubble(
            key: ChatWidgetKeys.messageBubble(message.messageId),
            message: message,
            avatarUrl: avatarUrl,
            onRetry: () => unawaited(cubit.retry(message.messageId)),
          ),
          (message: _, day: final DateTime day) => Padding(
            padding: AppSpacing.vSm,
            child: AppDividerText(text: context.chatDay(day).toUpperCase()),
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  /// Newest first (the list is reversed), with a day divider above the
  /// first message of each day.
  static List<({ChatMessage? message, DateTime? day})> _rows(
    List<ChatMessage> messages,
  ) {
    final rows = <({ChatMessage? message, DateTime? day})>[];
    for (var i = messages.length - 1; i >= 0; i--) {
      final message = messages[i];
      rows.add((message: message, day: null));
      final at = message.sentAt;
      final before = i > 0 ? messages[i - 1].sentAt : null;
      if (at != null &&
          (before == null || !DateTimeUtils.isSameDay(at, before))) {
        rows.add((message: null, day: at));
      }
    }
    return rows;
  }
}

/// First load without a cache: bubbles of the real shape, shimmering.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  static const int _count = 4;

  @override
  Widget build(BuildContext context) => ListView.builder(
    reverse: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: _Messages.padding,
    itemCount: _count,
    itemBuilder: (_, index) => _SkeletonBubble(own: index.isEven),
  );
}

/// One placeholder bubble (also ends the list while older history loads).
class _SkeletonBubble extends StatelessWidget {
  const _SkeletonBubble({this.own = false});

  final bool own;

  static const int _placeholderLength = 16;

  @override
  Widget build(BuildContext context) => ChatBubble(
    message: ChatMessage(
      messageId: '',
      senderId: '',
      receiverId: '',
      isOwn: own,
      message: AppStrings.emptyValue * _placeholderLength,
    ),
  ).skeletonize();
}
