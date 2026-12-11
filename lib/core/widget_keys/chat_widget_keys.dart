import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the chat feature (`lib/features/chat`). Every value starts with `chat_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class ChatWidgetKeys {
  const ChatWidgetKeys._();

  // ══ Feature: Chat

  // ── Screen: Chat | lib/features/chat/presentation/screens/chat_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const page = ValueKey<String>('chat_chat_page');

  /// App bar: other person's name and subtitle | AppAppBar | read | added 2026-12-09
  static const appBar = ValueKey<String>('chat_chat_appBar');

  /// Message list | ListView | scroll | added 2026-12-09
  static const messageList = ValueKey<String>('chat_chat_messageList');

  /// No conversations yet | AppEmptyState | read | added 2026-12-09
  static const emptyState = ValueKey<String>('chat_chat_emptyState');

  /// Message bubble by message id | ChatBubble | read | added 2026-12-09
  static ValueKey<String> messageBubble(String id) =>
      ValueKey<String>('chat_chat_messageBubble_$id');

  /// Retry a failed message by message id | PressableContainer | tap | added 2026-12-09
  static ValueKey<String> retryLink(String id) =>
      ValueKey<String>('chat_chat_retryLink_$id');

  /// Message input | CustomFormField | type | added 2026-12-09
  static const messageField = ValueKey<String>('chat_chat_messageField');

  /// Send a photo (camera or gallery) | PressableContainer | tap | added 2026-12-09
  static const attachButton = ValueKey<String>('chat_chat_attachButton');

  /// Send message | PressableContainer | tap | added 2026-12-09
  static const sendButton = ValueKey<String>('chat_chat_sendButton');

  /// Photo in an image message by message id; opens the viewer | UniversalImage | tap | added 2026-12-11
  static ValueKey<String> imageMessage(String id) =>
      ValueKey<String>('chat_chat_imageMessage_$id');

  // ── Screen: Messages | lib/features/chat/presentation/screens/conversations_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const conversationsPage = ValueKey<String>('chat_conversations_page');

  /// Search by name | CustomFormField | type | added 2026-12-09
  static const conversationsSearchField = ValueKey<String>(
    'chat_conversations_searchField',
  );

  /// Conversation list | CustomScrollView | scroll | added 2026-12-09
  static const conversationsList = ValueKey<String>('chat_conversations_list');

  /// No conversations | AppEmptyState | read | added 2026-12-09
  static const conversationsEmptyState = ValueKey<String>(
    'chat_conversations_emptyState',
  );

  /// Conversation row by conversation id | ConversationTile | tap, long-press | added 2026-12-09
  static ValueKey<String> conversationTile(String id) =>
      ValueKey<String>('chat_conversations_tile_$id');

  /// Other person's name by conversation id | Text | read | added 2026-12-09
  static ValueKey<String> conversationNameText(String id) =>
      ValueKey<String>('chat_conversations_nameText_$id');

  /// Unread count by conversation id | ChatUnreadBadge | read | added 2026-12-09
  static ValueKey<String> conversationUnreadBadge(String id) =>
      ValueKey<String>('chat_conversations_unreadBadge_$id');

  /// Delete chat confirmation | AppDialog | wait | added 2026-12-09
  static const deleteDialog = ValueKey<String>(
    'chat_conversations_deleteDialog',
  );

  /// Confirm delete | AppButton | tap | added 2026-12-09
  static const deleteConfirmButton = ValueKey<String>(
    'chat_conversations_deleteConfirmButton',
  );
}
