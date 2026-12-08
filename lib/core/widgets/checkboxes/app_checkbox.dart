import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';

/// The app's checkbox (design): a rounded square — light-gray outline when
/// off; black outline with a filled inner square when on. Optional [label]
/// to the right; the whole row is tappable (at least 48 dp tall).
///
/// ```dart
/// AppCheckbox(value: state.rememberMe, onChanged: (v) => cubit.setRememberMe(v), label: l10n.kRememberMe)
/// ```
/// `onChanged: null` = disabled (dimmed). Keep [value] in a bloc / cubit.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Text to the right of the box (Caption relaxed: 12 / 400, line height 18).
  final String? label;

  bool get _enabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = AnimatedContainer(
      duration: AppMotion.fast,
      width: AppSizes.checkbox,
      height: AppSizes.checkbox,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.checkbox,
        border: Border.all(
          color: value ? colors.primary : colors.outlineVariant,
          width: AppSizes.borderThick,
        ),
      ),
      child: AnimatedOpacity(
        duration: AppMotion.fast,
        opacity: value ? 1 : 0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: AppRadius.checkboxFill,
          ),
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        checked: value,
        child: Opacity(
          opacity: _enabled ? 1 : AppOpacity.disabledContent,
          child: PressableContainer(
            onTap: _enabled ? () => onChanged!(!value) : null,
            // No press-scale on the checkbox row (design).
            pressedScale: PressableContainer.noScale,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  box,
                  if (label != null) ...[
                    AppSpacing.hGapSm,
                    Flexible(
                      child: Text(
                        label!,
                        style: AppTextStyles.captionRelaxed.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
