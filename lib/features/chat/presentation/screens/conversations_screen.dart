import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/mixins/mixins.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_participant.dart';
import '../args/chat_args.dart';
import '../bloc/conversations/conversations_cubit.dart';
import '../widgets/conversation_tile.dart';
import 'chat_screen.dart';

/// Messages (no design: built from the app's list screens): every chat,
/// newest first, searchable by name; tap to open, long-press to delete.
/// Paged on scroll, pull to refresh.
class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  static const String routeName = '/chats';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<ConversationsCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _ConversationsView(),
  );
}

class _ConversationsView extends StatefulWidget {
  const _ConversationsView();

  @override
  State<_ConversationsView> createState() => _ConversationsViewState();
}

class _ConversationsViewState extends State<_ConversationsView>
    with InfiniteScrollMixin {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ConversationsCubit>();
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
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _open(ChatConversation conversation) async {
    final cubit = context.read<ConversationsCubit>()
      ..markRead(conversation.conversationId);
    await context.push(
      ChatScreen.routeName,
      extra: ChatArgs(
        peerId: conversation.peer.id,
        name: conversation.peer.name,
        imageUrl: conversation.peer.imageUrl,
      ),
    );
    // Its last message may have changed.
    await cubit.refresh();
  }

  Future<void> _confirmDelete(ChatConversation conversation) async {
    final l10n = context.l10n;
    final cubit = context.read<ConversationsCubit>();
    final confirmed = await AppDialog.show(
      context,
      key: ChatWidgetKeys.deleteDialog,
      icon: UniversalImage(path: Assets.svgs.bin.path),
      title: l10n.kDeleteConversationTitle,
      message: l10n.kDeleteConversationMessage,
      confirmLabel: l10n.kYesDelete,
      confirmKey: ChatWidgetKeys.deleteConfirmButton,
    );
    if (confirmed) await cubit.delete(conversation.conversationId);
  }

  void _onMessage(BuildContext context, ConversationsState state) {
    if (state.errorMessage case final message?) {
      alertService.showErrorMessage(message);
    } else if (state.successMessage case final message?) {
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kConversationDeleted : message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<ConversationsCubit, ConversationsState>(
      listenWhen: (a, b) =>
          (b.errorMessage != null && a.errorMessage != b.errorMessage) ||
          (b.successMessage != null && a.successMessage != b.successMessage),
      listener: _onMessage,
      child: AppScaffold(
        key: ChatWidgetKeys.conversationsPage,
        appBar: AppAppBar(title: l10n.kMessages),
        body: Column(
          children: [
            AppSpacing.vGapSm,
            CustomFormField(
              key: ChatWidgetKeys.conversationsSearchField,
              controller: _searchController,
              focusNode: _searchFocus,
              hintText: l10n.kSearchByName,
              textInputAction: TextInputAction.search,
              onChanged: context.read<ConversationsCubit>().search,
            ),
            Expanded(
              child: _List(
                controller: _scrollController,
                onOpen: _open,
                onDelete: _confirmDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.controller,
    required this.onOpen,
    required this.onDelete,
  });

  final ScrollController controller;
  final Future<void> Function(ChatConversation) onOpen;
  final Future<void> Function(ChatConversation) onDelete;

  @override
  Widget build(BuildContext context) =>
      CustomScrollView(
        key: ChatWidgetKeys.conversationsList,
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          const SliverToBoxAdapter(child: AppSpacing.vGapMd),
          BlocBuilder<ConversationsCubit, ConversationsState>(
            buildWhen: (a, b) =>
                a.conversations != b.conversations ||
                a.loadingMore != b.loadingMore ||
                a.deletingId != b.deletingId,
            builder: (context, data) {
              final list = data.conversations;
              if (list == null) return const _Skeleton();
              if (list.isEmpty) {
                return SliverEmptyFill(
                  bottom: context.bottomInset,
                  child: AppEmptyState(
                    key: ChatWidgetKeys.conversationsEmptyState,
                    image: AppSoftCircle(
                      child: UniversalImage(
                        path: Assets.svgs.emptyChat.path,
                        width: AppSizes.emptyChatIcon,
                        height: AppSizes.emptyChatIcon,
                      ),
                    ),
                    title: context.l10n.kNoConversationsYet,
                  ),
                );
              }
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => AppSpacing.vGapSmd,
                    itemBuilder: (context, i) {
                      final conversation = list[i];
                      return EntranceAnimation(
                        delay: AppMotion.stagger(
                          i % AppConstants.defaultPageSize,
                        ),
                        child: ConversationTile(
                          key: ChatWidgetKeys.conversationTile(
                            conversation.conversationId,
                          ),
                          conversation: conversation,
                          deleting:
                              data.deletingId == conversation.conversationId,
                          onTap: () => unawaited(onOpen(conversation)),
                          onLongPress: () => unawaited(onDelete(conversation)),
                        ),
                      );
                    },
                  ),
                  if (data.loadingMore)
                    const SliverToBoxAdapter(
                      child: Column(
                        children: [AppSpacing.vGapSmd, _PlaceholderTile()],
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppSpacing.md + context.bottomInset,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ).withPullToRefresh(
        onRefresh: () => context.read<ConversationsCubit>().refresh(),
      );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  static const int _count = 6;

  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: _count,
    separatorBuilder: (_, _) => AppSpacing.vGapSmd,
    itemBuilder: (_, _) => const _PlaceholderTile(),
  );
}

/// A row of the real shape, shimmering (first load, next page).
class _PlaceholderTile extends StatelessWidget {
  const _PlaceholderTile();

  static const int _placeholderLength = 12;

  @override
  Widget build(BuildContext context) => ConversationTile(
    conversation: ChatConversation(
      conversationId: '',
      peer: ChatParticipant(
        id: '',
        name: AppStrings.emptyValue * _placeholderLength,
      ),
    ),
    onTap: () {},
    onLongPress: () {},
  ).skeletonize();
}
