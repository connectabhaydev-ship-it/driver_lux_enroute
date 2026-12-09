import 'package:meta/meta.dart';

import '../../../../core/services/realtime_service/realtime_topics.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/chat_conversation.dart';
import 'chat_message_model.dart';
import 'chat_participant_model.dart';

/// A `chatSummaryList[]` row, also the cache shape. The API doc has no
/// example: the last message is read from `lastMessage` or the row itself,
/// the person from `chatUserDetails`.
@immutable
abstract final class ChatConversationModel {
  const ChatConversationModel._();

  /// Null without the other person's id.
  static ChatConversation? fromJson(Object? value, {String? myId}) {
    final json = JsonUtils.toMap(value);
    if (json == null) return null;
    final peer = ChatParticipantModel.fromJson(json['chatUserDetails']);
    if (peer == null) return null;
    final last = ChatMessageModel.fromJson(
      json['lastMessage'] ?? json,
      myId: myId,
    );
    final conversationId =
        JsonUtils.toText(json['conversationId']) ??
        last?.conversationId ??
        (myId == null ? null : RealtimeTopics.conversationId(myId, peer.id));
    if (conversationId == null) return null;
    return ChatConversation(
      conversationId: conversationId,
      peer: peer,
      lastMessage: last,
      unreadCount: JsonUtils.toInt(json['unReadCount']) ?? 0,
    );
  }

  static List<ChatConversation> listFromJson(Object? value, {String? myId}) => [
    if (value is List)
      for (final item in value) ?fromJson(item, myId: myId),
  ];

  static Map<String, dynamic> toJson(ChatConversation c) => {
    'conversationId': c.conversationId,
    'chatUserDetails': ChatParticipantModel.toJson(c.peer),
    'lastMessage': switch (c.lastMessage) {
      final m? => ChatMessageModel.fromEntity(m).toJson(),
      null => null,
    },
    'unReadCount': c.unreadCount,
  };
}
