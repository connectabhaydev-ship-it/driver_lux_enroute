import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../data/models/chat_message_model.dart';
import '../../../domain/entities/chat_event.dart';
import '../../../domain/entities/chat_message.dart';
import '../../../domain/use_cases/chat_use_case.dart';

part 'chat_state.dart';

/// The conversation with [peerId], cached per person so it opens with the
/// last messages. [open] subscribes to the live topic, says we're in the
/// chat and re-reads the newest page silently (opening it over REST also
/// marks received messages read); scrolling up loads older pages. Sending
/// is optimistic: `sending` until the broker echoes it back, then receipts
/// move it to delivered / read. A reconnect re-reads the newest page, since
/// frames published while offline are not replayed.
class ChatCubit extends HydratedCubit<ChatState> {
  ChatCubit({required this.peerId, required ChatUseCase chatUseCase})
    : _chat = chatUseCase,
      super(const ChatState());

  final String peerId;
  final ChatUseCase _chat;

  StreamSubscription<ChatEvent>? _events;
  StreamSubscription<bool>? _connection;

  @override
  String get id => peerId;

  Future<void> open() async {
    _events ??= _chat.events(peerId).listen(_onEvent);
    _connection ??= _chat.connectionChanges.listen((connected) {
      if (!connected) return;
      _chat.setChatOpen(peerId, open: true);
      unawaited(refresh());
    });
    _chat.setChatOpen(peerId, open: true);
    await refresh();
  }

  /// The newest page again. Shown messages stay; ones the page doesn't have
  /// (not sent yet, failed, or newer live ones) are kept after it.
  Future<void> refresh() async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await _chat.getMessages(peerId);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: _message(e),
          messages: state.messages ?? const [],
        ),
      ),
      (page) {
        final ids = {for (final m in page.messages) m.messageId};
        final newest = page.messages.lastOrNull?.sentAt;
        final kept = [
          for (final m in state.messages ?? const <ChatMessage>[])
            if (!ids.contains(m.messageId) &&
                (m.isLocalOnly || _isAfter(m.sentAt, newest)))
              m,
        ];
        emit(
          state.copyWith(
            messages: [...page.messages, ...kept],
            totalCount: page.totalCount,
            serverCount: page.messages.length,
            apiStatus: ApiStatus.success,
            loadingMore: false,
          ),
        );
      },
    );
  }

  /// The next older page, put before the shown messages. A failure keeps
  /// them and is a toast; scrolling again retries.
  Future<void> loadMore() async {
    final messages = state.messages;
    if (messages == null || !state.hasMore || state.isBusy) return;
    emit(state.copyWith(loadingMore: true, clearError: true));
    final result = await _chat.getMessages(peerId, offset: state.serverCount);
    if (isClosed || !state.loadingMore) return;
    result.fold(
      (e) =>
          emit(state.copyWith(loadingMore: false, errorMessage: _message(e))),
      (page) {
        final shown = {for (final m in state.messages ?? messages) m.messageId};
        final serverCount = state.serverCount + page.messages.length;
        emit(
          state.copyWith(
            messages: [
              for (final m in page.messages)
                if (!shown.contains(m.messageId)) m,
              ...?state.messages,
            ],
            serverCount: serverCount,
            // An empty page means nothing older, whatever the total says.
            totalCount: page.messages.isEmpty ? serverCount : page.totalCount,
            loadingMore: false,
          ),
        );
      },
    );
  }

  /// Sends [text] (blank is ignored); it shows at once.
  void send(String text) {
    final message = _chat.sendText(peerId, text);
    if (message == null) return;
    emit(state.copyWith(messages: [...?state.messages, message]));
  }

  /// Sends the picked image at [path]: it shows at once from the file,
  /// then is uploaded and published.
  Future<void> sendImage(String path) async {
    final draft = _chat.draftImage(peerId, path);
    if (draft == null) return;
    emit(state.copyWith(messages: [...?state.messages, draft]));
    await _publishImage(draft);
  }

  /// Sends a failed message again (an image re-uploads if it has no URL).
  Future<void> retry(String messageId) async {
    final message = _find(messageId);
    if (message == null || !message.status.isFailed) return;
    final sending = message.copyWith(status: ChatMessageStatus.sending);
    _replace(sending);
    if (message.isImage) return _publishImage(sending);
    if (!_chat.resend(sending)) {
      _replace(sending.copyWith(status: ChatMessageStatus.failed));
    }
  }

  Future<void> _publishImage(ChatMessage message) async {
    final result = await _chat.sendImage(message);
    final current = isClosed ? null : _find(message.messageId);
    if (current == null) return;
    // The broker's echo may have marked it sent during the upload.
    _replace(
      result.copyWith(
        status: current.status == ChatMessageStatus.sending
            ? result.status
            : current.status,
      ),
    );
  }

  void _onEvent(ChatEvent event) {
    switch (event.type) {
      case ChatEventType.chat:
        _onMessage(event.message!);
      case ChatEventType.delivered when event.receiverId == peerId:
        _advanceOwn(ChatMessageStatus.delivered, upTo: event.messageId);
      case ChatEventType.read when event.senderId == peerId:
      case ChatEventType.isSeen when event.receiverId == peerId:
        _advanceOwn(ChatMessageStatus.read);
      case ChatEventType.isOnline when event.senderId == peerId:
        emit(state.copyWith(peerOnline: true));
      case ChatEventType.isOffline when event.senderId == peerId:
        emit(state.copyWith(peerOnline: false));
      case _:
        break;
    }
  }

  /// A new message is appended; our own echo marks the message sent.
  void _onMessage(ChatMessage message) {
    final shown = _find(message.messageId);
    if (shown != null) {
      if (shown.isOwn) {
        _replace(
          shown.copyWith(
            status: shown.status.advanceTo(ChatMessageStatus.sent),
          ),
        );
      }
      return;
    }
    emit(state.copyWith(messages: [...?state.messages, message]));
    // Read while the chat is open.
    if (!message.isOwn) _chat.markRead(peerId);
  }

  /// Our published messages (up to [upTo] when given) move to [status].
  void _advanceOwn(ChatMessageStatus status, {String? upTo}) {
    final messages = state.messages;
    if (messages == null) return;
    final last = upTo == null
        ? messages.length - 1
        : messages.indexWhere((m) => m.messageId == upTo);
    final end = last < 0 ? messages.length - 1 : last;
    var changed = false;
    final updated = <ChatMessage>[];
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      final next = i <= end && m.isOwn && !m.isLocalOnly
          ? m.status.advanceTo(status)
          : m.status;
      changed |= next != m.status;
      updated.add(next == m.status ? m : m.copyWith(status: next));
    }
    if (changed) emit(state.copyWith(messages: updated));
  }

  ChatMessage? _find(String messageId) =>
      state.messages?.where((m) => m.messageId == messageId).firstOrNull;

  void _replace(ChatMessage message) => emit(
    state.copyWith(
      messages: [
        for (final m in state.messages ?? const <ChatMessage>[])
          m.messageId == message.messageId ? message : m,
      ],
    ),
  );

  static bool _isAfter(DateTime? at, DateTime? newest) =>
      at == null || newest == null || at.isAfter(newest);

  static String? _message(Exception e) =>
      e is RequestCancelledException ? null : e.toString();

  @override
  Future<void> close() async {
    _chat.setChatOpen(peerId, open: false);
    await _events?.cancel();
    await _connection?.cancel();
    return super.close();
  }

  /// Restores the newest messages (no status, error or presence); null on
  /// bad data.
  @override
  ChatState? fromJson(Map<String, dynamic> json) {
    try {
      final messages = ChatMessageModel.listFromJson(json['messages']);
      final serverCount = messages.where((m) => !m.isLocalOnly).length;
      return ChatState(
        messages: messages,
        serverCount: serverCount,
        totalCount: (json['totalCount'] as num?)?.toInt() ?? serverCount,
      );
    } on Object {
      return null;
    }
  }

  /// Only the newest page is cached, so the cache stays small.
  @override
  Map<String, dynamic>? toJson(ChatState state) {
    final messages = state.messages;
    if (messages == null) return null;
    final newest = messages.length > AppConstants.chatPageSize
        ? messages.sublist(messages.length - AppConstants.chatPageSize)
        : messages;
    return {
      'messages': [
        for (final m in newest) ChatMessageModel.fromEntity(m).toJson(),
      ],
      'totalCount': state.totalCount,
    };
  }
}
