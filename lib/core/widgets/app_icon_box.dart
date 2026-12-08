import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// White rounded box with a hairline border and card shadow around an icon
/// or logo (design: profile menu icons, payment card logos).
class AppIconBox extends StatelessWidget {
  const AppIconBox({
    required this.child,
    this.size = AppSizes.menuIconBox,
    this.height,
    this.elevated = true,
    this.circle = false,
    this.glowColor,
    super.key,
  });

  final Widget child;
  final double size;

  /// Null = square ([size]); set it for a wide box (trip card car image).
  final double? height;

  /// False = no card shadow, border only (trip card car image).
  final bool elevated;

  /// True = round box (Pickup date "Book a Car" icon).
  final bool circle;

  /// Set = coloured glow instead of the card shadow, 1 px border and the
  /// icon-box radius (settings rows).
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final glow = glowColor;
    return Container(
      width: size,
      height: height ?? size,
      alignment: Alignment.center,
      padding: AppSpacing.allXs,
      decoration: BoxDecoration(
        color: colors.surface,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle
            ? null
            : (glow == null ? AppRadius.card : AppRadius.iconBox),
        border: Border.all(
          color: colors.outlineVariant,
          width: glow == null ? AppSizes.borderHairline : AppSizes.borderThin,
        ),
        boxShadow: !elevated
            ? null
            : glow == null
            ? AppElevation.shadows(AppElevation.card, colors.shadow)
            : AppElevation.glow(glow),
      ),
      child: child,
    );
  }
}
