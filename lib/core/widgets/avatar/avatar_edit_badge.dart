import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// The edit-photo button (provided `edit_avatar` icon on a soft yellow circle) shown over the
/// bottom-right edge of [AppAvatar].
class AvatarEditBadge extends StatelessWidget {
  const AvatarEditBadge({
    required this.onTap,
    super.key = CommonWidgetKeys.avatarEditButton,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableContainer(
    onTap: onTap,
    tooltip: context.l10n.kEditPhoto,
    child: Container(
      width: AppSizes.avatarBadge,
      height: AppSizes.avatarBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(
          context.colors.tertiary.withValues(alpha: AppOpacity.badgeTint),
          context.colors.surface,
        ),
      ),
      child: UniversalImage(
        path: Assets.svgs.editAvatar.path,
        width: AppSizes.iconSm,
        height: AppSizes.iconSm,
      ),
    ),
  );
}
