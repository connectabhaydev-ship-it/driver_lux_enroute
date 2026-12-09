import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'chat_message.dart';

/// A frame on the conversation topic. [message] is set for [ChatEventType.chat].
@immutable
class ChatEvent extends Equatable {
  const ChatEvent({
    required this.type,
    this.senderId,
    this.receiverId,
    this.messageId,
    this.conversationId,
    this.message,
    this.at,
  });

  final ChatEventType type;
  final String? senderId;
  final String? receiverId;

  /// `chat`: the message; `delivered`: the latest delivered message.
  final String? messageId;
  final String? conversationId;
  final ChatMessage? message;

  /// `delivered`: `deliveredAt`.
  final DateTime? at;

  @override
  List<Object?> get props => [
    type,
    senderId,
    receiverId,
    messageId,
    conversationId,
    message,
    at,
  ];
}
