import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';

/// Outline of an [AppTile].
enum AppTileShape {
  /// Fully rounded (design: saved / recent places: Small Text 14/500 title,
  /// Body 14/400 gray subtitle).
  pill,

  /// Card corners (design: payment methods, help options).
  card,
}

/// A light-gray tile: optional leading icon, title, optional subtitle and
/// optional trailing widget. Tappable when [onTap] is set (press effect).
///
/// ```dart
/// AppTile(leading: Assets.svgs.locationPin.svg(), title: 'Home', subtitle: address, onTap: …)
/// AppTile(shape: AppTileShape.card, leading: bankLogo, title: bank, subtitle: masked, trailing: …)
/// ```
class AppTile extends StatelessWidget {
  const AppTile({
    required this.title,
    this.titleBadge,
    this.subtitle,
    this.subtitleMaxLines = 2,
    this.footer,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.shape = AppTileShape.pill,
    this.leadingSize = AppSizes.iconMd,
    this.minHeight = AppSizes.listTileHeight,
    this.pressedScale = PressableContainer.defaultScale,
    super.key,
  });

  final String title;

  /// Small badge right after the title (e.g. "Default" on a card), so
  /// the lines below keep the full width.
  final Widget? titleBadge;
  final String? subtitle;

  /// Lines the subtitle may take before it ellipsizes.
  final int subtitleMaxLines;

  /// Extra line under the subtitle (e.g. card holder · expiry).
  final Widget? footer;

  /// A provided asset widget or image, in a [leadingSize] box.
  final Widget? leading;

  /// Box size for [leading] (e.g. [AppSizes.menuIconBox] for a card logo).
  final double leadingSize;

  /// Minimum tile height; content plus padding can still grow it (large text).
  final double minHeight;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Long press (e.g. a card's actions sheet).
  final VoidCallback? onLongPress;

  /// Press scale when tappable ([PressableContainer.noScale] = no shrink).
  final double pressedScale;
  final AppTileShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPill = shape == AppTileShape.pill;
    final tile = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: isPill ? AppRadius.rFull : AppRadius.card,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme(
              data: IconThemeData(
                color: colors.onSurface,
                size: AppSizes.iconMd,
              ),
              child: SizedBox.square(dimension: leadingSize, child: leading),
            ),
            AppSpacing.hGapMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        // Two lines, so long labels ("Terms and Conditions")
                        // stay whole on narrow screens and with large text.
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (isPill
                                    ? context.text.labelLarge
                                    : context.text.titleMedium)
                                ?.copyWith(color: colors.onSurface),
                      ),
                    ),
                    if (titleBadge != null) ...[AppSpacing.hGapSm, titleBadge!],
                  ],
                ),
                if (subtitle != null) ...[
                  AppSpacing.vGapXxs,
                  Text(
                    subtitle!,
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (footer != null) ...[AppSpacing.vGapXxs, footer!],
              ],
            ),
          ),
          if (trailing != null) ...[AppSpacing.hGapMd, trailing!],
        ],
      ),
    );
    return onTap == null && onLongPress == null
        ? tile
        : MergeSemantics(
            child: PressableContainer(
              onTap: onTap,
              onLongPress: onLongPress,
              pressedScale: pressedScale,
              child: tile,
            ),
          );
  }
}
