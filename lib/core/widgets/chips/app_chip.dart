import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';

/// Small selectable option (design: time slots "10:30 am · 11:00 am").
/// Selected = yellow fill; otherwise white with a light outline.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      child: PressableContainer(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          height: AppSizes.chipHeight,
          padding: AppSpacing.hMd,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.tertiary : colors.surface,
            borderRadius: AppRadius.chip,
            border: Border.all(
              color: selected ? colors.tertiary : colors.outlineVariant,
              width: AppSizes.borderThin,
            ),
          ),
          child: Text(
            label,
            style: context.text.labelLarge?.copyWith(
              color: selected ? colors.onTertiary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
