import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/chat_message.dart';

/// A message from history (`chatList[]`), a live `chat` frame or the cache
/// (same keys, plus `status`). Not read: Mongo's `__v`.
@immutable
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.messageId,
    required super.senderId,
    required super.receiverId,
    required super.isOwn,
    super.message,
    super.type,
    super.userType,
    super.sentAt,
    super.additionalData,
    super.status,
    super.serverId,
    super.conversationId,
    super.uniqueId,
    super.productId,
    super.isRead,
    super.isDelivered,
    super.readAt,
    super.deliveredAt,
  });

  /// Null without an id (`messageId` or `_id`) or sender. [myId] decides
  /// [isOwn] when the frame has no `isOwnMessage` (live frames).
  static ChatMessageModel? fromJson(Object? value, {String? myId}) {
    final json = JsonUtils.toMap(value);
    if (json == null) return null;
    // History items (`chatList[]`) carry only the Mongo `_id`; live frames
    // and the cache carry `messageId`.
    final messageId =
        JsonUtils.toText(json['messageId']) ?? JsonUtils.toText(json['_id']);
    final senderId = JsonUtils.toText(json['senderId']);
    if (messageId == null || senderId == null) return null;
    final isOwn = json.containsKey('isOwnMessage')
        ? JsonUtils.toBool(json['isOwnMessage'])
        : senderId == myId;
    final isRead = JsonUtils.toBool(json['isRead']);
    final isDelivered = JsonUtils.toBool(json['isDelivered']);
    final cached = ChatMessageStatus.values.asNameMap()[json['status']];
    return ChatMessageModel(
      messageId: messageId,
      senderId: senderId,
      receiverId: JsonUtils.toText(json['receiverId']) ?? '',
      isOwn: isOwn,
      message: JsonUtils.toText(json['message']),
      type: ChatMessageType.fromApi(json['type'] as String?),
      userType: ChatUserType.fromApi(json['userType'] as String?),
      sentAt: JsonUtils.fromEpochSeconds(json['sentAt']),
      additionalData: json['additionalData'] is List
          ? List<Object?>.unmodifiable(json['additionalData'] as List)
          : const [],
      // A message still `sending` when cached never went out: failed.
      status: cached == ChatMessageStatus.sending
          ? ChatMessageStatus.failed
          : cached ??
                (isRead
                    ? ChatMessageStatus.read
                    : isDelivered
                    ? ChatMessageStatus.delivered
                    : ChatMessageStatus.sent),
      serverId: JsonUtils.toText(json['_id']),
      conversationId: JsonUtils.toText(json['conversationId']),
      uniqueId: JsonUtils.toText(json['uniqueId']),
      productId: JsonUtils.toText(json['productId']),
      isRead: isRead,
      isDelivered: isDelivered,
      readAt: JsonUtils.fromEpochSeconds(json['readAt']),
      deliveredAt: JsonUtils.fromEpochSeconds(json['deliveredAt']),
    );
  }

  static List<ChatMessage> listFromJson(Object? value, {String? myId}) => [
    if (value is List)
      for (final item in value) ?fromJson(item, myId: myId),
  ];

  factory ChatMessageModel.fromEntity(ChatMessage m) => ChatMessageModel(
    messageId: m.messageId,
    senderId: m.senderId,
    receiverId: m.receiverId,
    isOwn: m.isOwn,
    message: m.message,
    type: m.type,
    userType: m.userType,
    sentAt: m.sentAt,
    additionalData: m.additionalData,
    status: m.status,
    serverId: m.serverId,
    conversationId: m.conversationId,
    uniqueId: m.uniqueId,
    productId: m.productId,
    isRead: m.isRead,
    isDelivered: m.isDelivered,
    readAt: m.readAt,
    deliveredAt: m.deliveredAt,
  );

  /// The `chat` event published to the conversation topic: every field the
  /// server needs (`sentAt` in epoch seconds, `type` from the allowed list).
  Map<String, dynamic> toEvent() => {
    'eventType': ChatEventType.chat.name,
    'senderId': senderId,
    'receiverId': receiverId,
    'message': message ?? '',
    'type': (type ?? ChatMessageType.text).name,
    if (userType != null) 'userType': userType!.name,
    'messageId': messageId,
    'sentAt': JsonUtils.toEpochSeconds(sentAt ?? DateTime.now()),
    'additionalData': additionalData,
  };

  /// The cache shape: every field, plus [status].
  Map<String, dynamic> toJson() => {
    'messageId': messageId,
    'senderId': senderId,
    'receiverId': receiverId,
    'isOwnMessage': isOwn,
    'message': message,
    'type': type?.name,
    'userType': userType?.name,
    'sentAt': JsonUtils.toEpochSecondsOrNull(sentAt),
    'additionalData': additionalData,
    'status': status.name,
    '_id': serverId,
    'conversationId': conversationId,
    'uniqueId': uniqueId,
    'productId': productId,
    'isRead': isRead,
    'isDelivered': isDelivered,
    'readAt': JsonUtils.toEpochSecondsOrNull(readAt),
    'deliveredAt': JsonUtils.toEpochSecondsOrNull(deliveredAt),
  };
}
