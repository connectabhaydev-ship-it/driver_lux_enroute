import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/chat_participant.dart';

/// `currentUser` of the history response. The doc has no example, so the
/// inbox's `chatUserDetails` keys are read too (`userId`, `firstName`,
/// `image` / `profilePic`, `isOnline`, `lastSeen`).
@immutable
class ChatParticipantModel extends ChatParticipant {
  const ChatParticipantModel({
    required super.id,
    super.name,
    super.imageUrl,
    super.isOnline,
    super.lastSeen,
  });

  static ChatParticipantModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    if (json == null) return null;
    final id =
        JsonUtils.toText(json['_id']) ?? JsonUtils.toText(json['userId']);
    if (id == null) return null;
    final name = [
      JsonUtils.toText(json['firstName']),
      JsonUtils.toText(json['lastName']),
    ].nonNulls.join(' ').trim();
    return ChatParticipantModel(
      id: id,
      name: name.isEmpty ? JsonUtils.toText(json['name']) : name,
      imageUrl:
          JsonUtils.toText(json['image']) ??
          JsonUtils.toText(json['profilePic']),
      isOnline: JsonUtils.toBool(json['isOnline']),
      lastSeen: JsonUtils.fromEpochSeconds(json['lastSeen']),
    );
  }

  /// The cache shape (the keys [fromJson] reads first).
  static Map<String, dynamic> toJson(ChatParticipant p) => {
    'userId': p.id,
    'firstName': p.name,
    'image': p.imageUrl,
    'isOnline': p.isOnline,
    'lastSeen': JsonUtils.toEpochSecondsOrNull(p.lastSeen),
  };
}
