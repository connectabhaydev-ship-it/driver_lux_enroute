import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Small fully rounded label tinted with an [AppTone] (design: "Default" on
/// the default payment card): tone text on a light tone fill and border,
/// or [filled] for a solid tone fill.
class AppToneBadge extends StatelessWidget {
  const AppToneBadge({
    required this.label,
    required this.tone,
    this.filled = false,
    this.leading,
    super.key,
  });

  final String label;
  final AppTone tone;

  /// Solid tone background instead of the light tint.
  final bool filled;

  /// Small glyph before the label (e.g. a star before a rating).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = tone.color(colors);
    return Container(
      padding: AppSpacing.hSm.add(AppSpacing.vXxs),
      decoration: BoxDecoration(
        color: filled
            ? color
            : color.withValues(alpha: AppOpacity.toneContainer),
        borderRadius: AppRadius.rFull,
        border: Border.all(
          color: filled
              ? color
              : color.withValues(alpha: AppOpacity.toneBorder),
          width: AppSizes.borderThin,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading case final leading?) ...[leading, AppSpacing.hGapXxs],
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: filled ? tone.onColor(colors) : tone.textColor(colors),
            ),
          ),
        ],
      ),
    );
  }
}
