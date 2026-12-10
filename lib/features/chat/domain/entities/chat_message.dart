import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// One chat message, from history (`chatList[]`) or live (a `chat` frame).
/// Live frames carry only the sender's fields; the server ids
/// ([serverId], [conversationId], [uniqueId]) and read data come with
/// history.
@immutable
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.isOwn,
    this.message,
    this.type,
    this.userType,
    this.sentAt,
    this.additionalData = const [],
    this.status = ChatMessageStatus.sent,
    this.serverId,
    this.conversationId,
    this.uniqueId,
    this.productId,
    this.isRead = false,
    this.isDelivered = false,
    this.readAt,
    this.deliveredAt,
  });

  /// The UUID made by the sender's phone: de-dupe and echo matching.
  final String messageId;
  final String senderId;
  final String receiverId;

  /// Sent by the signed-in user (`isOwnMessage`, else `senderId` = me).
  final bool isOwn;

  /// Text, or the caption of media.
  final String? message;
  final ChatMessageType? type;
  final ChatUserType? userType;
  final DateTime? sentAt;

  /// Media URLs and metadata, stored as given.
  final List<Object?> additionalData;

  /// Our own messages only: sending → sent → delivered → read, or failed.
  final ChatMessageStatus status;

  /// Mongo `_id`, `conversationId`, `uniqueId`, legacy `productId`.
  final String? serverId;
  final String? conversationId;
  final String? uniqueId;
  final String? productId;

  final bool isRead;
  final bool isDelivered;
  final DateTime? readAt;
  final DateTime? deliveredAt;

  /// Only on our phone: not published yet, or the publish failed.
  bool get isLocalOnly =>
      status == ChatMessageStatus.sending || status.isFailed;

  bool get isImage => type == ChatMessageType.image;

  /// The same message as [other]: the same id, or (history has only the
  /// server `_id`, live frames our `messageId`) the same sender, type, text
  /// and send second.
  bool isSameAs(ChatMessage other) =>
      messageId == other.messageId ||
      (senderId == other.senderId &&
          type == other.type &&
          message == other.message &&
          sentAt != null &&
          other.sentAt != null &&
          _second(sentAt!) == _second(other.sentAt!));

  static int _second(DateTime at) =>
      at.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;

  /// An image message's URL (`additionalData[0].url`), once uploaded.
  String? get imageUrl => _media(_urlKey);

  /// An image still on this phone (`additionalData[0].path`): shown and
  /// uploaded before it's published.
  String? get localImagePath => _media(_pathKey);

  /// Width ÷ height from `additionalData`, when the sender gave both.
  double? get imageAspectRatio {
    final first = additionalData.firstOrNull;
    if (first is! Map) return null;
    final width = first['width'];
    final height = first['height'];
    return width is num && height is num && width > 0 && height > 0
        ? width / height
        : null;
  }

  String? _media(String key) {
    final first = additionalData.firstOrNull;
    final value = first is Map ? first[key] : null;
    return value is String && value.isNotEmpty ? value : null;
  }

  static const String _urlKey = 'url';
  static const String _pathKey = 'path';

  /// `additionalData` of an image (the shape agreed in the MQTT guide).
  static List<Object?> imageData({
    String? url,
    String? localPath,
    int? width,
    int? height,
  }) => [
    {_urlKey: ?url, _pathKey: ?localPath, 'width': ?width, 'height': ?height},
  ];

  ChatMessage copyWith({
    ChatMessageStatus? status,
    List<Object?>? additionalData,
  }) => ChatMessage(
    messageId: messageId,
    senderId: senderId,
    receiverId: receiverId,
    isOwn: isOwn,
    message: message,
    type: type,
    userType: userType,
    sentAt: sentAt,
    additionalData: additionalData ?? this.additionalData,
    status: status ?? this.status,
    serverId: serverId,
    conversationId: conversationId,
    uniqueId: uniqueId,
    productId: productId,
    isRead: isRead,
    isDelivered: isDelivered,
    readAt: readAt,
    deliveredAt: deliveredAt,
  );

  @override
  List<Object?> get props => [
    messageId,
    senderId,
    receiverId,
    isOwn,
    message,
    type,
    userType,
    sentAt,
    additionalData,
    status,
    serverId,
    conversationId,
    uniqueId,
    productId,
    isRead,
    isDelivered,
    readAt,
    deliveredAt,
  ];
}
