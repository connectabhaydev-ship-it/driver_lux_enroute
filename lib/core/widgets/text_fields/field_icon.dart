import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// Leading or trailing icon of a text field (20px icon,
/// [AppSpacing.inputHorizontal] from the field edge, 8 gap to the text). Takes
/// an SVG asset [path] and draws it in the field-icon grey, so every field
/// icon has the same size and colour (pass `tint: false` for a full-colour
/// asset). With [onTap] the whole padded area is tappable (e.g. the password
/// visibility toggle).
class FieldIcon extends StatelessWidget {
  const FieldIcon.leading(
    this.path, {
    super.key,
    this.onTap,
    this.semanticLabel,
    this.tint = true,
  }) : _leading = true;

  const FieldIcon.trailing(
    this.path, {
    super.key,
    this.onTap,
    this.semanticLabel,
    this.tint = true,
  }) : _leading = false;

  /// Asset path, e.g. `Assets.svgs.lock.path`.
  final String path;
  final VoidCallback? onTap;

  /// Screen-reader label and tooltip; pass one with [onTap].
  final String? semanticLabel;

  /// Draw the asset in the field-icon grey; false keeps its own colours.
  final bool tint;
  final bool _leading;

  @override
  Widget build(BuildContext context) {
    final icon = _icon(context);
    return onTap == null
        ? icon
        : PressableContainer(
            onTap: onTap,
            semanticLabel: semanticLabel,
            tooltip: semanticLabel,
            child: icon,
          );
  }

  Widget _icon(BuildContext context) => Padding(
    padding: _leading
        ? const EdgeInsetsDirectional.only(
            start: AppSpacing.inputHorizontal,
            end: AppSpacing.sm,
          )
        : const EdgeInsetsDirectional.only(
            start: AppSpacing.sm,
            end: AppSpacing.inputHorizontal,
          ),
    // Every icon sits in the same 20×20 box (Center loosens the field's tight
    // icon height). The box sets the size, not the image's width/height: the
    // SVG renderer derives width from height, so a wide asset would overflow.
    // scaleDown keeps each asset at its designed size within the box.
    child: Center(
      widthFactor: 1,
      child: SizedBox.square(
        dimension: AppSizes.fieldIcon,
        child: UniversalImage(
          path: path,
          fit: BoxFit.scaleDown,
          color: tint ? Theme.of(context).colorScheme.onSurfaceVariant : null,
        ),
      ),
    ),
  );
}
