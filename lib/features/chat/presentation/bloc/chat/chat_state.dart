part of 'chat_cubit.dart';

/// The conversation: [messages] oldest first (null until first loaded), the
/// history total, how many came from the server (the next page's offset),
/// load status, the last error (toasted once) and whether the other person
/// has this chat open.
@immutable
class ChatState extends Equatable {
  const ChatState({
    this.messages,
    this.totalCount = 0,
    this.serverCount = 0,
    this.apiStatus = ApiStatus.initial,
    this.loadingMore = false,
    this.errorMessage,
    this.peerOnline = false,
  });

  /// Null before the first load (no cache): the screen shows its skeleton.
  final List<ChatMessage>? messages;

  /// `totalCount` of the last page loaded.
  final int totalCount;

  /// History messages loaded so far: the next older page starts here (live
  /// messages shift the server's offsets; duplicates are skipped).
  final int serverCount;

  /// The newest page (open / reconnect / pull) status.
  final ApiStatus apiStatus;

  /// An older page is being fetched.
  final bool loadingMore;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// The other person has this chat open (`isOnline` / `isOffline`).
  final bool peerOnline;

  bool get isFirstLoad => messages == null;

  bool get isEmpty => messages?.isEmpty ?? false;

  /// Older history remains on the server.
  bool get hasMore => serverCount < totalCount;

  bool get isBusy => apiStatus.isLoading || loadingMore;

  ChatState copyWith({
    List<ChatMessage>? messages,
    int? totalCount,
    int? serverCount,
    ApiStatus? apiStatus,
    bool? loadingMore,
    String? errorMessage,
    bool clearError = false,
    bool? peerOnline,
  }) => ChatState(
    messages: messages ?? this.messages,
    totalCount: totalCount ?? this.totalCount,
    serverCount: serverCount ?? this.serverCount,
    apiStatus: apiStatus ?? this.apiStatus,
    loadingMore: loadingMore ?? this.loadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    peerOnline: peerOnline ?? this.peerOnline,
  );

  @override
  List<Object?> get props => [
    messages,
    totalCount,
    serverCount,
    apiStatus,
    loadingMore,
    errorMessage,
    peerOnline,
  ];
}
