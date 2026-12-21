import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Unread messages from [peerId] (the chat button's badge).
@immutable
class PeerUnreadState extends Equatable {
  const PeerUnreadState({this.peerId, this.conversationId, this.count = 0});

  final String? peerId;

  /// Null until there is a chat with [peerId].
  final String? conversationId;
  final int count;

  PeerUnreadState copyWith({String? conversationId, int? count}) =>
      PeerUnreadState(
        peerId: peerId,
        conversationId: conversationId ?? this.conversationId,
        count: count ?? this.count,
      );

  @override
  List<Object?> get props => [peerId, conversationId, count];
}
