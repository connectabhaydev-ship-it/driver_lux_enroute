import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/peer_unread_count.dart';

/// `data` of `GET /chat/unreadCount?peerId=`:
/// `{ conversationId (null = no chat yet), unreadMessages }`.
@immutable
abstract final class PeerUnreadCountModel {
  const PeerUnreadCountModel._();

  /// Null when [value] isn't an object or has no count.
  static PeerUnreadCount? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    if (json == null) return null;
    final count = JsonUtils.toInt(json['unreadMessages']);
    if (count == null) return null;
    return PeerUnreadCount(
      conversationId: JsonUtils.toText(json['conversationId']),
      unreadMessages: count,
    );
  }
}
