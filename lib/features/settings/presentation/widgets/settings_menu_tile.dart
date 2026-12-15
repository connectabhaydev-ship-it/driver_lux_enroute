import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Settings menu card (design: icon in a white rounded box, title, optional
/// chevron). [muted] fills the card gray (the navigation rows).
class SettingsMenuTile extends StatelessWidget {
  const SettingsMenuTile({
    required this.iconPath,
    required this.title,
    required this.onTap,
    this.showChevron = true,
    this.muted = true,
    this.trailing,
    super.key,
  });

  /// Provided SVG asset path (`Assets.svgs.x.path`).
  final String iconPath;
  final String title;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool muted;

  /// Shown before the chevron (e.g. the Messages unread count).
  final Widget? trailing;

  /// SVGs that fill their whole viewBox; the others have inner padding.
  static final Set<String> _unpaddedIcons = {
    Assets.svgs.lock.path,
    Assets.svgs.termsAndConditions.path,
    Assets.svgs.logout.path,
  };

  /// Unpadded icons are drawn smaller, so every glyph looks about 20 tall.
  double get _iconSize =>
      _unpaddedIcons.contains(iconPath) ? AppSizes.iconSm : AppSizes.iconMd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableContainer(
      onTap: onTap,
      child: Container(
        // 40 icon box + 2 × 8 = 56 tall (matches the customer app).
        padding: AppSpacing.hMd.add(AppSpacing.vSm),
        decoration: BoxDecoration(
          color: muted ? colors.surfaceContainer : colors.surface,
          borderRadius: AppRadius.rLg,
          border: Border.all(
            color: colors.outlineVariant,
            width: AppSizes.borderHairline,
          ),
        ),
        child: Row(
          children: [
            AppIconBox(
              size: AppSizes.menuIconBoxSm,
              glowColor: colors.tertiary,
              // Tinted so every row matches, whatever colour the SVG ships in.
              child: UniversalImage(
                path: iconPath,
                width: _iconSize,
                height: _iconSize,
                color: colors.tertiary,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyLarge?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
            if (trailing case final widget?) ...[widget, AppSpacing.hGapSm],
            if (showChevron) UniversalImage(path: Assets.svgs.arrowRight.path),
          ],
        ),
      ),
    );
  }
}
