import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import '../universal_image.dart';
import 'avatar_edit_badge.dart';

/// Rounded-square profile photo (design: profile header, personal details)
/// with the provided `default_avatar` on the yellow tone when there's no photo, and an optional [badge] at the
/// bottom-right (e.g. the edit-photo button).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    this.imageUrl,
    this.filePath,
    this.size = AppSizes.avatarXl,
    this.badge,
    this.onTap,
    this.onEdit,
    super.key,
  });

  /// How far the badge hangs below the photo; content under an avatar with a
  /// badge starts below this.
  static const double badgeOverhang = AppSpacing.smd;

  final String? imageUrl;

  /// Local image path (a just-picked photo); wins over [imageUrl].
  final String? filePath;
  final double size;

  /// Small widget over the bottom-right edge (a provided icon in a circle).
  final Widget? badge;
  final VoidCallback? onTap;

  /// Shows the edit-photo badge (provided `edit_avatar` icon) and
  /// calls this on tap. Ignored when [badge] is given.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = imageUrl;
    final filePath = this.filePath;
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(size * AppRadius.avatarRatio),
      child: SizedBox.square(
        dimension: size,
        child: filePath != null && filePath.isNotEmpty
            ? UniversalImage(
                path: filePath,
                sourceType: ImageSourceType.file,
                width: size,
                height: size,
                fit: BoxFit.cover,
              )
            : url == null || url.isEmpty
            ? ColoredBox(
                color: colors.tertiary,
                child: Center(
                  child: UniversalImage(
                    path: Assets.svgs.defaultAvatar.path,
                    width: size / 2,
                    height: size / 2,
                  ),
                ),
              )
            : UniversalImage.network(url, width: size, height: size),
      ),
    );
    final onEdit = this.onEdit;
    final effectiveBadge =
        badge ?? (onEdit == null ? null : AvatarEditBadge(onTap: onEdit));
    final avatar = effectiveBadge == null
        ? photo
        : Stack(
            clipBehavior: Clip.none,
            children: [
              photo,
              PositionedDirectional(
                bottom: -badgeOverhang,
                end: -AppSpacing.sm,
                child: effectiveBadge,
              ),
            ],
          );
    return onTap == null
        ? avatar
        : PressableContainer(onTap: onTap, child: avatar);
  }
}
