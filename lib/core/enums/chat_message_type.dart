import '../utils/enum_utils.dart';

/// A chat message's `type`. Anything else is rejected by the server.
enum ChatMessageType {
  text,
  image,
  audio,
  video,
  document,
  venue,
  post,
  event,
  missedCall;

  bool get isText => this == text;

  /// The API value, or null when unknown.
  static ChatMessageType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);
}
