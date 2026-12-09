part of 'conversations_cubit.dart';

/// The inbox: [conversations] newest first (null until first loaded), the
/// name [search], paging and load status, a delete in progress, and the
/// last error / success message (toasted once).
@immutable
class ConversationsState extends Equatable {
  const ConversationsState({
    this.conversations,
    this.search = '',
    this.hasMore = false,
    this.apiStatus = ApiStatus.initial,
    this.loadingMore = false,
    this.deletingId,
    this.errorMessage,
    this.successMessage,
  });

  final List<ChatConversation>? conversations;
  final String search;

  /// The last page was full, so more may follow.
  final bool hasMore;
  final ApiStatus apiStatus;
  final bool loadingMore;

  /// The conversation being deleted (its row is dimmed).
  final String? deletingId;
  final String? errorMessage;

  /// After a delete: the server's message, or `''` for the app's own text.
  final String? successMessage;

  bool get isFirstLoad => conversations == null;

  bool get isBusy => apiStatus.isLoading || loadingMore;

  ConversationsState copyWith({
    List<ChatConversation>? conversations,
    String? search,
    bool? hasMore,
    ApiStatus? apiStatus,
    bool? loadingMore,
    String? deletingId,
    bool clearDeleting = false,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) => ConversationsState(
    conversations: conversations ?? this.conversations,
    search: search ?? this.search,
    hasMore: hasMore ?? this.hasMore,
    apiStatus: apiStatus ?? this.apiStatus,
    loadingMore: loadingMore ?? this.loadingMore,
    deletingId: clearDeleting ? null : deletingId ?? this.deletingId,
    errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
    successMessage: clearMessages
        ? null
        : successMessage ?? this.successMessage,
  );

  @override
  List<Object?> get props => [
    conversations,
    search,
    hasMore,
    apiStatus,
    loadingMore,
    deletingId,
    errorMessage,
    successMessage,
  ];
}
