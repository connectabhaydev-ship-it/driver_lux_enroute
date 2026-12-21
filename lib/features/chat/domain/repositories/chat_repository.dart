import 'package:dartz/dartz.dart';

import '../entities/chat_conversation.dart';
import '../entities/chat_event.dart';
import '../entities/chat_message.dart';
import '../entities/chat_page.dart';
import '../entities/peer_unread_count.dart';

/// Chat with one person ([peerId] = the other person's id): history over
/// REST, live messages and receipts over the realtime connection.
abstract class ChatRepository {
  /// The signed-in user's id; null when signed out.
  String? get myId;

  /// One page of history from [offset] (0 = newest page, oldest first).
  /// Opening it marks everything received there as read.
  Future<Either<Exception, ChatPage>> getMessages({
    required String peerId,
    required int offset,
    required int limit,
  });

  /// Live frames of the conversation with [peerId]: subscribed while
  /// listened to.
  Stream<ChatEvent> events(String peerId);

  /// Conversation ids of chat pushes received while the app is open (the
  /// inbox and the badge refresh on them).
  Stream<String?> get newMessagePushes;

  /// The same pushes as chat events (`chat` without the message body):
  /// sender, receiver, conversation and message id, for counting them.
  Stream<ChatEvent> get newMessagePushEvents;

  /// Realtime connection changes (re-read history after a reconnect).
  Stream<bool> get connectionChanges;

  /// A new text message to [peerId], published at once: `sending`, or
  /// `failed` when it couldn't be published. Null when signed out.
  ChatMessage? sendText({required String peerId, required String text});

  /// Publishes [message] again; true when published.
  bool resend(ChatMessage message);

  /// A new image message to [peerId], not sent yet: `sending`, showing the
  /// local file until [sendImage] uploads it. Null when signed out.
  ChatMessage? draftImage({required String peerId, required String path});

  /// Uploads [message]'s image (unless it already has a URL), then
  /// publishes it. Returns it with the URL, `sending`, or `failed`.
  Future<ChatMessage> sendImage(ChatMessage message);

  /// Tells [peerId] we read what they sent (chat open, message arrived).
  void markRead(String peerId);

  /// We opened ([open]) or closed the chat with [peerId]: presence for
  /// them, and no banner for its pushes while open.
  void setChatOpen(String peerId, {required bool open});

  /// One page of the inbox (newest first), filtered by name with [search].
  Future<Either<Exception, List<ChatConversation>>> getConversations({
    required int offset,
    required int limit,
    String? search,
  });

  /// Conversations with unread messages (the badge).
  Future<Either<Exception, int>> getUnreadCount();

  /// Messages from [peerId] we haven't read (the chat button's badge).
  Future<Either<Exception, PeerUnreadCount>> getPeerUnreadCount(String peerId);

  /// Hides the conversation for us; the server's readable message.
  Future<Either<Exception, String>> deleteConversation(String conversationId);
}
