import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// Light-gray rounded box with a hairline border that groups content
/// (design: earnings transaction card; same look as the customer app's trip
/// card). [color] overrides the fill.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    required this.child,
    this.padding = AppSpacing.card,
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Null = light gray.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? colors.surfaceContainerHighest,
        borderRadius: AppRadius.tripCard,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: child,
    );
  }
}
