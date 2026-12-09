import '../utils/enum_utils.dart';

/// `eventType` of a frame on a conversation topic.
enum ChatEventType {
  /// A message (also the echo of our own publish).
  chat,

  /// Messages up to `messageId` reached the receiver's phone.
  delivered,

  /// The reader saw every message they received (`senderId` = reader).
  read,

  /// Same as [read], keyed by conversation (`receiverId` = reader).
  isSeen,

  /// The sender opened / closed this chat.
  isOnline,
  isOffline;

  /// The API value, or null when unknown (ignored).
  static ChatEventType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);
}
