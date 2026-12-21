import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Messages from one person we haven't read yet ([conversationId] is null
/// until there is a chat). Covers every trip with that person.
@immutable
class PeerUnreadCount extends Equatable {
  const PeerUnreadCount({this.conversationId, this.unreadMessages = 0});

  final String? conversationId;
  final int unreadMessages;

  @override
  List<Object?> get props => [conversationId, unreadMessages];
}
