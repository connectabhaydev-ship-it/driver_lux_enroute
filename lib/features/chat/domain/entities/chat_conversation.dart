import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'chat_message.dart';
import 'chat_participant.dart';

/// One row of the inbox (`chatSummaryList[]`): the other person, the last
/// message and how many of theirs are unread.
@immutable
class ChatConversation extends Equatable {
  const ChatConversation({
    required this.conversationId,
    required this.peer,
    this.lastMessage,
    this.unreadCount = 0,
  });

  /// The two ids sorted and joined with `.`.
  final String conversationId;
  final ChatParticipant peer;
  final ChatMessage? lastMessage;
  final int unreadCount;

  ChatConversation copyWith({int? unreadCount}) => ChatConversation(
    conversationId: conversationId,
    peer: peer,
    lastMessage: lastMessage,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  @override
  List<Object?> get props => [conversationId, peer, lastMessage, unreadCount];
}
