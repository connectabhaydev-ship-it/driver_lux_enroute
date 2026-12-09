import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// A soft yellow circle (the accent at badge tint) with [child] centred:
/// badge artwork on Rate Rider, the icon of the chat empty state.
class AppSoftCircle extends StatelessWidget {
  const AppSoftCircle({this.child, this.size = AppSizes.softCircle, super.key});

  final Widget? child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.alphaBlend(
            colors.tertiary.withValues(alpha: AppOpacity.badgeTint),
            colors.surface,
          ),
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}
