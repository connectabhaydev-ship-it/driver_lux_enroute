import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// The app's checkbox (design): a rounded square — light-gray outline when
/// off; filled black with a white check mark when on. Optional [label]
/// to the right; the whole row is tappable. No touch-target slack around
/// the row: it is as tall as its content, so screens set the gaps.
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
    this.labelSpans,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Text to the right of the box (Caption relaxed: 12 / 400, line height 18).
  final String? label;

  /// Rich label instead of [label], e.g. text with [AppCheckbox.link]s.
  final List<InlineSpan>? labelSpans;

  /// An underlined, tappable word inside [labelSpans]. A tap on it runs
  /// [onTap] only; the rest of the row still toggles the box.
  static InlineSpan link({
    required String text,
    required VoidCallback onTap,
    Key? key,
  }) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: Builder(
      builder: (context) => PressableContainer(
        key: key,
        onTap: onTap,
        pressedScale: PressableContainer.noScale,
        child: Text(
          text,
          style: AppTextStyles.captionRelaxed.copyWith(
            color: context.colors.onSurface,
            decoration: TextDecoration.underline,
            decorationColor: context.colors.onSurface,
          ),
        ),
      ),
    ),
  );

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
        color: value ? colors.primary : colors.surface,
        borderRadius: AppRadius.checkbox,
        border: Border.all(
          color: value ? colors.primary : colors.outlineVariant,
          width: AppSizes.borderThick,
        ),
      ),
      child: AnimatedOpacity(
        duration: AppMotion.fast,
        opacity: value ? 1 : 0,
        child: UniversalImage(
          path: Assets.svgs.check.path,
          color: colors.onPrimary,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                box,
                if (label != null || labelSpans != null) ...[
                  AppSpacing.hGapSm,
                  Flexible(
                    child: Text.rich(
                      TextSpan(text: label, children: labelSpans),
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
    );
  }
}
