import 'package:meta/meta.dart';

/// Opens Chat with one person: their id (the conversation and history key)
/// and what the app bar shows. [subtitle] is optional (e.g. the car on the
/// customer app); without it the bar says "Online" while they're in the chat.
@immutable
class ChatArgs {
  const ChatArgs({
    required this.peerId,
    this.name,
    this.subtitle,
    this.imageUrl,
  });

  final String peerId;
  final String? name;
  final String? subtitle;

  /// Their photo, beside each message they send.
  final String? imageUrl;
}
