import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// The driver's rounded-square photo; the gold placeholder with the person
/// icon when there is none (design: Settings header, Driver Details).
class DriverPhoto extends StatelessWidget {
  const DriverPhoto({
    this.url,
    this.size = AppSizes.avatarLg,
    this.borderRadius = AppRadius.rLg,
    this.iconSize,
    super.key,
  });

  final String? url;
  final double size;
  final BorderRadius borderRadius;

  /// Placeholder icon size; null keeps the icon's own size.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.primary,
        borderRadius: borderRadius,
      ),
      child: url == null || url.isEmpty
          ? UniversalImage(
              path: Assets.svgs.profileDummy.path,
              width: iconSize,
              height: iconSize,
            )
          : UniversalImage.network(url, width: size, height: size),
    );
  }
}
