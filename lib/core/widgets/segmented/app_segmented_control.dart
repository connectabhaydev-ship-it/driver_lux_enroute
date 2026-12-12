import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';

/// One option of [AppSegmentedControl].
@immutable
class AppSegment<T> {
  const AppSegment({
    required this.value,
    required this.label,
    required this.id,
  });

  final T value;
  final String label;

  /// Stable id for the widget key (`common_segmentedControl_option_<id>`),
  /// e.g. an enum's `name`.
  final String id;
}

/// Equal-width options, one selected (design: "Upcoming / Past",
/// "Pickup / Drop Off · Option for Hourly"). Selected = black with white
/// text; others = white with a light outline.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        for (final (i, segment) in segments.indexed) ...[
          if (i > 0) AppSpacing.hGapSm,
          Expanded(
            child: Semantics(
              selected: segment.value == selected,
              child: PressableContainer(
                key: CommonWidgetKeys.segment(segment.id),
                onTap: () => onChanged(segment.value),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  height: AppSizes.minTouchTarget,
                  alignment: Alignment.center,
                  padding: AppSpacing.hSm,
                  decoration: BoxDecoration(
                    color: segment.value == selected
                        ? colors.primary
                        : colors.surface,
                    borderRadius: AppRadius.segment,
                    border: Border.all(
                      color: segment.value == selected
                          ? colors.primary
                          : colors.outlineVariant,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  // Narrow screens and large text scale the label down to
                  // fit, so every option stays readable (no "Upcomi…").
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      segment.label,
                      maxLines: 1,
                      style: context.text.labelLarge?.copyWith(
                        color: segment.value == selected
                            ? colors.onPrimary
                            : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
