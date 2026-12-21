import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_conversation.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_event.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_page.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/peer_unread_count.dart';
import 'package:driver_lux_enroute/features/chat/domain/repositories/chat_repository.dart';

/// [ChatRepository] double: [pages] answers history by offset, [events] /
/// [connection] are driven by the test, [calls] records what was sent.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({this.pages = const {}, this.publishSucceeds = true});

  Map<int, ChatPage> pages;
  bool publishSucceeds;
  Exception? error;
  final List<String> calls = [];
  final eventsController = StreamController<ChatEvent>.broadcast();
  final connection = StreamController<bool>.broadcast();
  int _id = 0;

  Future<void> dispose() async {
    await eventsController.close();
    await connection.close();
    await pushes.close();
    await pushEvents.close();
  }

  @override
  String? get myId => 'me';

  @override
  Future<Either<Exception, ChatPage>> getMessages({
    required String peerId,
    required int offset,
    required int limit,
  }) async {
    calls.add('get:$offset');
    final e = error;
    if (e != null) return Left(e);
    return Right(pages[offset] ?? const ChatPage());
  }

  @override
  Stream<ChatEvent> events(String peerId) => eventsController.stream;

  @override
  Stream<bool> get connectionChanges => connection.stream;

  final pushes = StreamController<String?>.broadcast();

  @override
  Stream<String?> get newMessagePushes => pushes.stream;

  final pushEvents = StreamController<ChatEvent>.broadcast();

  @override
  Stream<ChatEvent> get newMessagePushEvents => pushEvents.stream;

  @override
  ChatMessage? sendText({required String peerId, required String text}) {
    calls.add('send:$text');
    final message = ChatMessage(
      messageId: 'local${_id++}',
      senderId: 'me',
      receiverId: peerId,
      isOwn: true,
      message: text,
      sentAt: DateTime(2026, 12, 9, 10),
      status: ChatMessageStatus.sending,
    );
    return publishSucceeds
        ? message
        : message.copyWith(status: ChatMessageStatus.failed);
  }

  @override
  bool resend(ChatMessage message) {
    calls.add('resend:${message.messageId}');
    return publishSucceeds;
  }

  @override
  void markRead(String peerId) => calls.add('read');

  @override
  void setChatOpen(String peerId, {required bool open}) =>
      calls.add('presence:$open');

  @override
  ChatMessage? draftImage({required String peerId, required String path}) =>
      ChatMessage(
        messageId: 'img${_id++}',
        senderId: 'me',
        receiverId: peerId,
        isOwn: true,
        type: ChatMessageType.image,
        sentAt: DateTime(2026, 12, 9, 10),
        additionalData: ChatMessage.imageData(localPath: path),
        status: ChatMessageStatus.sending,
      );

  /// Upload result for [sendImage]: a URL, or null to fail.
  String? uploadedUrl = 'https://cdn.test/a.jpg';

  @override
  Future<ChatMessage> sendImage(ChatMessage message) async {
    calls.add('image:${message.messageId}');
    final url = uploadedUrl;
    if (url == null || !publishSucceeds) {
      return message.copyWith(status: ChatMessageStatus.failed);
    }
    return message.copyWith(
      additionalData: ChatMessage.imageData(
        url: url,
        localPath: message.localImagePath,
      ),
    );
  }

  /// Inbox pages by offset; [unreadCount] for the badge.
  Map<int, List<ChatConversation>> conversations = {};
  int unreadCount = 0;

  @override
  Future<Either<Exception, List<ChatConversation>>> getConversations({
    required int offset,
    required int limit,
    String? search,
  }) async {
    calls.add('inbox:$offset:${search ?? ''}');
    final e = error;
    if (e != null) return Left(e);
    return Right(conversations[offset] ?? const []);
  }

  @override
  Future<Either<Exception, int>> getUnreadCount() async {
    calls.add('unread');
    return Right(unreadCount);
  }

  /// Answer of [getPeerUnreadCount]; [error] fails it.
  PeerUnreadCount peerUnread = const PeerUnreadCount();

  @override
  Future<Either<Exception, PeerUnreadCount>> getPeerUnreadCount(
    String peerId,
  ) async {
    calls.add('peerUnread:$peerId');
    final e = error;
    return e != null ? Left(e) : Right(peerUnread);
  }

  @override
  Future<Either<Exception, String>> deleteConversation(
    String conversationId,
  ) async {
    calls.add('delete:$conversationId');
    final e = error;
    return e != null ? Left(e) : const Right('');
  }
}
