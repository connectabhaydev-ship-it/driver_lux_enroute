import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/chat_message.dart';

/// One message (Chat design): ours on the right in a dark bubble, theirs on
/// the left in an outlined bubble beside their photo; the time under it
/// ("Now", "10:24 AM"). Ours says "Sending…" until confirmed, and "Not
/// sent. Tap to retry" ([onRetry]) when it failed.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    this.avatarUrl,
    this.onRetry,
    super.key,
  });

  final ChatMessage message;

  /// The other person's photo (their messages only).
  final String? avatarUrl;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final own = message.isOwn;
    final bubble = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: context.screenWidth * AppSizes.chatBubbleWidthFactor,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: own ? colors.primary : colors.surface,
          borderRadius: own ? AppRadius.chatBubbleOwn : AppRadius.chatBubble,
          border: own
              ? null
              : Border.all(
                  color: colors.outlineVariant,
                  width: AppSizes.borderThin,
                ),
        ),
        child: Padding(
          padding: message.isImage ? AppSpacing.allXs : AppSpacing.chatBubble,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.isImage) _ChatImage(message: message),
              if (message.message case final caption? when caption.isNotEmpty)
                Padding(
                  padding: message.isImage ? AppSpacing.allSm : EdgeInsets.zero,
                  child: Text(
                    caption,
                    style: text.labelLarge?.copyWith(
                      color: own ? colors.onPrimary : colors.onSurface,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final footer = _Footer(message: message, onRetry: onRetry);
    // Design: their photo sits level with the bubble's bottom edge, and the
    // time lines up under the bubble (not under the photo).
    return Padding(
      padding: AppSpacing.vXs,
      child: Column(
        crossAxisAlignment: own
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: own
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!own) ...[
                AppAvatar(imageUrl: avatarUrl, size: AppSizes.avatarSm),
                AppSpacing.hGapSm,
              ],
              Flexible(child: bubble),
            ],
          ),
          AppSpacing.vGapXs,
          Padding(
            padding: own
                ? EdgeInsets.zero
                : const EdgeInsetsDirectional.only(
                    start: AppSizes.avatarSm + AppSpacing.sm,
                  ),
            child: footer,
          ),
        ],
      ),
    );
  }
}

/// Time, "Sending…", or the retry link under a bubble.
class _Footer extends StatelessWidget {
  const _Footer({required this.message, this.onRetry});

  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final style = context.text.labelSmall;
    if (message.status.isFailed && message.isOwn) {
      return PressableContainer(
        key: ChatWidgetKeys.retryLink(message.messageId),
        onTap: onRetry,
        child: Text(
          l10n.kMessageNotSent,
          style: style?.copyWith(color: colors.error),
        ),
      );
    }
    final sentAt = message.sentAt;
    final label = message.isOwn && message.status == ChatMessageStatus.sending
        ? l10n.kSending
        : sentAt == null
        ? null
        : context.chatTime(sentAt);
    if (label == null) return const SizedBox.shrink();
    return Text(label, style: style?.copyWith(color: colors.onSurface));
  }
}

/// An image message: our own file while it uploads, then the URL (cached
/// on disk by [UniversalImage]). A tap opens it full screen.
class _ChatImage extends StatelessWidget {
  const _ChatImage({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final local = message.isOwn ? message.localImagePath : null;
    final url = message.imageUrl;
    const width = AppSizes.chatImageWidth;
    final height =
        width /
        (message.imageAspectRatio ?? AppSizes.chatImageDefaultAspectRatio);
    if (local == null && url == null) {
      return const SizedBox(width: width, height: width);
    }
    final path = local ?? url!;
    final sourceType = local != null
        ? ImageSourceType.file
        : ImageSourceType.network;
    final label = context.l10n.kChatPhoto;
    return UniversalImage(
      key: ChatWidgetKeys.imageMessage(message.messageId),
      path: path,
      sourceType: sourceType,
      onTap: () => context.push(
        ImageViewerScreen.routeName,
        extra: ImageViewerArgs(
          path: path,
          sourceType: sourceType,
          semanticLabel: label,
        ),
      ),
      width: width,
      height: height,
      fit: BoxFit.cover,
      borderRadius: AppRadius.rMd,
      semanticLabel: label,
    );
  }
}
