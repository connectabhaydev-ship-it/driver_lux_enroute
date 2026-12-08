import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// The edit-photo button (provided `profile_image_edit` icon) shown over the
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
    child: SizedBox.square(
      dimension: AppSizes.avatarBadge,
      child: UniversalImage(path: Assets.svgs.profileImageEdit.path),
    ),
  );
}
