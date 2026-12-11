import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/chat_conversation.dart';
import 'chat_unread_badge.dart';

/// An inbox row (no design: built from the settings row look): photo, name,
/// last message ("Photo" for an image), its time and the unread count.
/// Tap opens the chat; long-press asks to delete it.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    required this.conversation,
    required this.onTap,
    required this.onLongPress,
    this.deleting = false,
    super.key,
  });

  final ChatConversation conversation;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Dimmed while it's being deleted.
  final bool deleting;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final last = conversation.lastMessage;
    final preview = last == null
        ? null
        : last.isImage
        ? context.l10n.kChatPhoto
        : last.message;
    final at = last?.sentAt;
    final unread = conversation.unreadCount > 0;
    return AnimatedOpacity(
      opacity: deleting ? AppOpacity.halfEmphasis : 1,
      duration: AppMotion.fast,
      child: PressableContainer(
        onTap: deleting ? null : onTap,
        onLongPress: deleting ? null : onLongPress,
        child: Container(
          padding: AppSpacing.card,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.rLg,
            border: Border.all(
              color: colors.outlineVariant,
              width: AppSizes.borderThin,
            ),
          ),
          child: Row(
            children: [
              AppAvatar(
                imageUrl: conversation.peer.imageUrl,
                size: AppSizes.avatarMd,
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.peer.name ?? AppStrings.emptyValue,
                      key: ChatWidgetKeys.conversationNameText(
                        conversation.conversationId,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(
                        fontWeight: AppFonts.semiBold,
                      ),
                    ),
                    if (preview != null && preview.isNotEmpty) ...[
                      AppSpacing.vGapXxs,
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          // Ellipsis clips to the line: 100% would crop the glyphs.
                          height: AppTextStyles.captionMediumLineHeight,
                          color: unread
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (at != null)
                    Text(
                      context.chatTime(at),
                      style: text.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  if (unread) ...[
                    AppSpacing.vGapXs,
                    ChatUnreadBadge(
                      key: ChatWidgetKeys.conversationUnreadBadge(
                        conversation.conversationId,
                      ),
                      count: conversation.unreadCount,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
