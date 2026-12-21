import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/chat_event.dart';
import '../../../domain/use_cases/chat_use_case.dart';
import 'peer_unread_state.dart';

/// Unread messages from one person (Active Ride's chat button), cached so
/// the badge shows at once. [follow] fetches the count once (screen open);
/// after that each new message from them adds one, without a call: an MQTT
/// `chat` frame or a `newMessage` push (de-duplicated by message id, so one
/// message counts once). While the chat is open ([chatOpened] →
/// [chatClosed]) nothing is counted, and closing it clears the badge
/// locally: the server's read is processed async, so a fetch right then
/// could still show the old count. A failed fetch keeps the count, silently
/// (a badge is background data).
class PeerUnreadCubit extends HydratedCubit<PeerUnreadState> {
  PeerUnreadCubit({required ChatUseCase chatUseCase})
    : _chat = chatUseCase,
      super(const PeerUnreadState());

  final ChatUseCase _chat;

  /// MQTT frames of the conversation and `newMessage` pushes.
  final List<StreamSubscription<ChatEvent>> _sources = [];

  /// Message ids already counted, so a message that comes over MQTT and as
  /// a push (or is redelivered) counts once.
  final Set<String> _counted = {};
  bool _chatOpen = false;

  /// Counts [peerId]'s messages (null: stops). Same person: no-op.
  Future<void> follow(String? peerId) async {
    if (peerId == state.peerId && _sources.isNotEmpty) return;
    await _stop();
    _counted.clear();
    if (peerId != state.peerId) emit(PeerUnreadState(peerId: peerId));
    if (peerId == null) return;
    _sources.addAll([
      _chat.events(peerId).listen(_onFrame),
      _chat.newMessagePushEvents.listen(_onPush),
    ]);
    await _fetch();
  }

  Future<void> _fetch() async {
    final peerId = state.peerId;
    if (peerId == null || _chatOpen) return;
    final result = await _chat.getPeerUnreadCount(peerId);
    if (isClosed || peerId != state.peerId || _chatOpen) return;
    result.fold(
      (_) {},
      (unread) => emit(
        state.copyWith(
          conversationId: unread.conversationId,
          count: unread.unreadMessages,
        ),
      ),
    );
  }

  void chatOpened() => _chatOpen = true;

  void chatClosed() {
    _chatOpen = false;
    if (!isClosed) emit(state.copyWith(count: 0));
  }

  /// A `chat` frame on the conversation topic: theirs only.
  void _onFrame(ChatEvent event) {
    final message = event.message;
    if (event.type != ChatEventType.chat || message == null || message.isOwn) {
      return;
    }
    _count(message.messageId, message.conversationId);
  }

  /// A `newMessage` push: only from the person followed.
  void _onPush(ChatEvent event) {
    if (event.senderId == null || event.senderId != state.peerId) return;
    _count(event.messageId, event.conversationId);
  }

  void _count(String? messageId, String? conversationId) {
    if (_chatOpen || isClosed) return;
    if (messageId != null && !_counted.add(messageId)) return;
    emit(
      state.copyWith(conversationId: conversationId, count: state.count + 1),
    );
  }

  Future<void> _stop() async {
    for (final source in _sources) {
      await source.cancel();
    }
    _sources.clear();
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }

  @override
  PeerUnreadState? fromJson(Map<String, dynamic> json) {
    final peerId = JsonUtils.toText(json['peerId']);
    if (peerId == null) return null;
    return PeerUnreadState(
      peerId: peerId,
      conversationId: JsonUtils.toText(json['conversationId']),
      count: JsonUtils.toInt(json['count']) ?? 0,
    );
  }

  @override
  Map<String, dynamic>? toJson(PeerUnreadState state) => {
    'peerId': state.peerId,
    'conversationId': state.conversationId,
    'count': state.count,
  };
}
