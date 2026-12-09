import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A person in a chat (`currentUser` of the history response).
@immutable
class ChatParticipant extends Equatable {
  const ChatParticipant({
    required this.id,
    this.name,
    this.imageUrl,
    this.isOnline = false,
    this.lastSeen,
  });

  final String id;
  final String? name;
  final String? imageUrl;
  final bool isOnline;
  final DateTime? lastSeen;

  @override
  List<Object?> get props => [id, name, imageUrl, isOnline, lastSeen];
}
