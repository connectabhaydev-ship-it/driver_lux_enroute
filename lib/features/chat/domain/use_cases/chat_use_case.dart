import 'package:dartz/dartz.dart';

import '../../../../core/constants/constants.dart';
import '../entities/chat_conversation.dart';
import '../entities/chat_event.dart';
import '../entities/chat_message.dart';
import '../entities/chat_page.dart';
import '../entities/peer_unread_count.dart';
import '../repositories/chat_repository.dart';

class ChatUseCase {
  ChatUseCase(this._repository);

  final ChatRepository _repository;

  String? get myId => _repository.myId;

  /// The page of history from [offset] (counted from the newest message).
  Future<Either<Exception, ChatPage>> getMessages(
    String peerId, {
    int offset = 0,
  }) => _repository.getMessages(
    peerId: peerId,
    offset: offset,
    limit: AppConstants.chatPageSize,
  );

  Stream<ChatEvent> events(String peerId) => _repository.events(peerId);

  Stream<bool> get connectionChanges => _repository.connectionChanges;

  Stream<String?> get newMessagePushes => _repository.newMessagePushes;

  Stream<ChatEvent> get newMessagePushEvents =>
      _repository.newMessagePushEvents;

  /// Null for blank [text] or when signed out.
  ChatMessage? sendText(String peerId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return _repository.sendText(peerId: peerId, text: trimmed);
  }

  bool resend(ChatMessage message) => _repository.resend(message);

  void markRead(String peerId) => _repository.markRead(peerId);

  ChatMessage? draftImage(String peerId, String path) =>
      _repository.draftImage(peerId: peerId, path: path);

  Future<ChatMessage> sendImage(ChatMessage message) =>
      _repository.sendImage(message);

  void setChatOpen(String peerId, {required bool open}) =>
      _repository.setChatOpen(peerId, open: open);

  /// The inbox page from [offset], filtered by name with [search].
  Future<Either<Exception, List<ChatConversation>>> getConversations({
    int offset = 0,
    String? search,
  }) => _repository.getConversations(
    offset: offset,
    limit: AppConstants.defaultPageSize,
    search: search,
  );

  Future<Either<Exception, int>> getUnreadCount() =>
      _repository.getUnreadCount();

  Future<Either<Exception, PeerUnreadCount>> getPeerUnreadCount(
    String peerId,
  ) => _repository.getPeerUnreadCount(peerId);

  Future<Either<Exception, String>> deleteConversation(String id) =>
      _repository.deleteConversation(id);
}
