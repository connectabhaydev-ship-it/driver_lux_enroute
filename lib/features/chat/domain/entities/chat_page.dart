import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'chat_message.dart';
import 'chat_participant.dart';

/// One page of history: [messages] oldest first (offset 0 is the newest
/// page), [totalCount] across all pages, and `currentUser`.
@immutable
class ChatPage extends Equatable {
  const ChatPage({
    this.messages = const [],
    this.totalCount = 0,
    this.currentUser,
  });

  final List<ChatMessage> messages;
  final int totalCount;
  final ChatParticipant? currentUser;

  @override
  List<Object?> get props => [messages, totalCount, currentUser];
}
