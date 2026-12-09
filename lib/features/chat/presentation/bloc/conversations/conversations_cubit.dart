import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/network/network.dart';
import '../../../data/models/chat_conversation_model.dart';
import '../../../domain/entities/chat_conversation.dart';
import '../../../domain/use_cases/chat_use_case.dart';

part 'conversations_state.dart';

/// The inbox (`GET /api/chat/summary`), page by page, searchable by name.
/// The first page without a search is cached; it's fetched on first open
/// only without a cache, silently again on pull to refresh, on a chat push
/// and when a chat is left (its last message and unread count changed). A
/// delete removes the row locally, without a refetch.
class ConversationsCubit extends HydratedCubit<ConversationsState> {
  ConversationsCubit({required ChatUseCase chatUseCase})
    : _chat = chatUseCase,
      super(const ConversationsState()) {
    _pushes = _chat.newMessagePushes.listen((_) => unawaited(refresh()));
  }

  final ChatUseCase _chat;
  late final StreamSubscription<String?> _pushes;
  Timer? _searchDebounce;

  Future<void> load() async {
    if (state.conversations != null) return;
    await refresh();
  }

  /// The first page again (for the current search), replacing the list.
  Future<void> refresh() async {
    if (state.apiStatus.isLoading) return;
    final search = state.search;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearMessages: true));
    final result = await _chat.getConversations(search: _query(search));
    // The search changed meanwhile: this page is stale.
    if (isClosed || search != state.search) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: _message(e),
          conversations: state.conversations ?? const [],
        ),
      ),
      (page) => emit(
        state.copyWith(
          conversations: page,
          hasMore: page.length >= AppConstants.defaultPageSize,
          apiStatus: ApiStatus.success,
          loadingMore: false,
        ),
      ),
    );
  }

  /// The next page, appended (rows already shown are skipped).
  Future<void> loadMore() async {
    final shown = state.conversations;
    if (shown == null || !state.hasMore || state.isBusy) return;
    final search = state.search;
    emit(state.copyWith(loadingMore: true, clearMessages: true));
    final result = await _chat.getConversations(
      offset: shown.length,
      search: _query(search),
    );
    if (isClosed || !state.loadingMore || search != state.search) return;
    result.fold(
      (e) =>
          emit(state.copyWith(loadingMore: false, errorMessage: _message(e))),
      (page) {
        final ids = {for (final c in shown) c.conversationId};
        emit(
          state.copyWith(
            conversations: [
              ...shown,
              for (final c in page)
                if (!ids.contains(c.conversationId)) c,
            ],
            hasMore: page.length >= AppConstants.defaultPageSize,
            loadingMore: false,
          ),
        );
      },
    );
  }

  /// Filters by the other person's name, after a short pause in typing.
  void search(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(AppMotion.searchDebounce, () {
      final query = text.trim();
      if (query == state.search) return;
      // A search starts from its own first page.
      emit(
        state.copyWith(
          search: query,
          apiStatus: ApiStatus.initial,
          loadingMore: false,
        ),
      );
      unawaited(refresh());
    });
  }

  /// Opened the chat: its messages are read now.
  void markRead(String conversationId) => _update(
    conversationId,
    (c) => c.unreadCount == 0 ? c : c.copyWith(unreadCount: 0),
  );

  /// Hides [conversationId] for us and drops the row.
  Future<void> delete(String conversationId) async {
    if (state.deletingId != null) return;
    emit(state.copyWith(deletingId: conversationId, clearMessages: true));
    final result = await _chat.deleteConversation(conversationId);
    if (isClosed) return;
    result.fold(
      (e) =>
          emit(state.copyWith(clearDeleting: true, errorMessage: _message(e))),
      (message) => emit(
        state.copyWith(
          clearDeleting: true,
          successMessage: message,
          conversations: [
            for (final c in state.conversations ?? const <ChatConversation>[])
              if (c.conversationId != conversationId) c,
          ],
        ),
      ),
    );
  }

  void _update(
    String conversationId,
    ChatConversation Function(ChatConversation) change,
  ) {
    final list = state.conversations;
    if (list == null) return;
    emit(
      state.copyWith(
        conversations: [
          for (final c in list)
            c.conversationId == conversationId ? change(c) : c,
        ],
      ),
    );
  }

  static String? _query(String search) => search.isEmpty ? null : search;

  static String? _message(Exception e) =>
      e is RequestCancelledException ? null : e.toString();

  @override
  Future<void> close() async {
    _searchDebounce?.cancel();
    await _pushes.cancel();
    return super.close();
  }

  /// Restores the first page (no search, status or messages); null on bad
  /// data.
  @override
  ConversationsState? fromJson(Map<String, dynamic> json) {
    try {
      final list = ChatConversationModel.listFromJson(json['conversations']);
      return ConversationsState(
        conversations: list,
        hasMore: list.length >= AppConstants.defaultPageSize,
      );
    } on Object {
      return null;
    }
  }

  /// Only the unfiltered first page is cached.
  @override
  Map<String, dynamic>? toJson(ConversationsState state) {
    final list = state.conversations;
    if (list == null || state.search.isNotEmpty) return null;
    return {
      'conversations': [
        for (final c in list.take(AppConstants.defaultPageSize))
          ChatConversationModel.toJson(c),
      ],
    };
  }
}
