import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/utils.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_event.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_page.dart';
import '../../domain/entities/peer_unread_count.dart';
import '../../domain/repositories/chat_repository.dart';
import '../chat_config.dart';
import '../data_sources/realtime/chat_realtime_data_source.dart';
import '../data_sources/remote/chat_remote_data_source.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._remote,
    this._realtime,
    this._auth,
    this._config,
    this._upload,
    this._notifications,
  );

  final ChatRemoteDataSource _remote;
  final ChatRealtimeDataSource _realtime;
  final BaseAuthService _auth;
  final ChatConfig _config;
  final BaseFileUploadService _upload;
  final BaseNotificationService _notifications;

  @override
  String? get myId => _auth.userId;

  @override
  Future<Either<Exception, ChatPage>> getMessages({
    required String peerId,
    required int offset,
    required int limit,
  }) => guardCall(
    () => _remote.getMessages(
      peerId: peerId,
      offset: offset,
      limit: limit,
      myId: myId,
    ),
  );

  @override
  Stream<ChatEvent> events(String peerId) {
    final me = myId;
    if (me == null) return const Stream.empty();
    return _realtime.events(myId: me, peerId: peerId);
  }

  @override
  Stream<bool> get connectionChanges => _realtime.connectionChanges;

  @override
  Stream<String?> get newMessagePushes => _notifications.pushes
      .where((push) => push.type == PushNotificationType.newMessage)
      .map((push) => push.conversationId);

  @override
  Stream<ChatEvent> get newMessagePushEvents => _notifications.pushes
      .where((push) => push.type == PushNotificationType.newMessage)
      .map(
        (push) => ChatEvent(
          type: ChatEventType.chat,
          senderId: push.senderId,
          messageId: push.chatMessageId,
          conversationId: push.conversationId,
        ),
      );

  @override
  ChatMessage? sendText({required String peerId, required String text}) {
    final me = myId;
    if (me == null) return null;
    final message = ChatMessageModel(
      messageId: IdUtils.uuidV4(),
      senderId: me,
      receiverId: peerId,
      isOwn: true,
      message: text,
      type: ChatMessageType.text,
      userType: _config.userType,
      sentAt: DateTime.now(),
      status: ChatMessageStatus.sending,
    );
    return _realtime.publishMessage(message)
        ? message
        : message.copyWith(status: ChatMessageStatus.failed);
  }

  @override
  bool resend(ChatMessage message) =>
      _realtime.publishMessage(ChatMessageModel.fromEntity(message));

  @override
  void markRead(String peerId) {
    final me = myId;
    if (me != null) _realtime.publishRead(myId: me, peerId: peerId);
  }

  @override
  ChatMessage? draftImage({required String peerId, required String path}) {
    final me = myId;
    if (me == null) return null;
    return ChatMessageModel(
      messageId: IdUtils.uuidV4(),
      senderId: me,
      receiverId: peerId,
      isOwn: true,
      message: '',
      type: ChatMessageType.image,
      userType: _config.userType,
      sentAt: DateTime.now(),
      additionalData: ChatMessage.imageData(localPath: path),
      status: ChatMessageStatus.sending,
    );
  }

  @override
  Future<ChatMessage> sendImage(ChatMessage message) async {
    var ready = message;
    if (message.imageUrl == null) {
      final path = message.localImagePath;
      if (path == null) {
        return message.copyWith(status: ChatMessageStatus.failed);
      }
      try {
        final url = await _upload.uploadImage(path, waitForStorage: true);
        final size = await ImageUtils.sizeOf(path);
        ready = message.copyWith(
          additionalData: ChatMessage.imageData(
            url: url,
            localPath: path,
            width: size?.width,
            height: size?.height,
          ),
        );
      } on Object catch (e, s) {
        AppLogger.warning(
          'Chat image upload failed',
          tag: 'Chat',
          error: e,
          stackTrace: s,
        );
        return message.copyWith(status: ChatMessageStatus.failed);
      }
    }
    // The other phone gets the URL only (`path` is ours).
    final published = ChatMessageModel.fromEntity(
      ready.copyWith(
        additionalData: [
          for (final item in ready.additionalData)
            if (item is Map) {...item}..remove('path') else item,
        ],
      ),
    );
    return _realtime.publishMessage(published)
        ? ready.copyWith(status: ChatMessageStatus.sending)
        : ready.copyWith(status: ChatMessageStatus.failed);
  }

  @override
  void setChatOpen(String peerId, {required bool open}) {
    final me = myId;
    if (me == null) return;
    _realtime.publishPresence(myId: me, peerId: peerId, online: open);
    _notifications.setOpenConversation(
      open ? RealtimeTopics.conversationId(me, peerId) : null,
    );
  }

  @override
  Future<Either<Exception, List<ChatConversation>>> getConversations({
    required int offset,
    required int limit,
    String? search,
  }) => guardCall(
    () => _remote.getConversations(
      offset: offset,
      limit: limit,
      search: search,
      myId: myId,
    ),
  );

  @override
  Future<Either<Exception, int>> getUnreadCount() =>
      guardCall(_remote.getUnreadCount);

  @override
  Future<Either<Exception, PeerUnreadCount>> getPeerUnreadCount(
    String peerId,
  ) => guardCall(() => _remote.getPeerUnreadCount(peerId));

  @override
  Future<Either<Exception, String>> deleteConversation(String conversationId) =>
      guardCall(() => _remote.deleteConversation(conversationId));
}
