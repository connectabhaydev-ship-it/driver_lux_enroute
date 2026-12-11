import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Large drag handle of `AppDraggableSheet` (design: centred black pill,
/// 134 × 4) with its gap above and below. Modal sheets keep the theme's
/// smaller handle.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  /// Looks equal above and below: the sheet's heading has about 8 dp of
  /// empty line space above its letters, which adds to the bottom gap.
  static const double _gapAbove = AppSpacing.md;
  static const double _gapBelow = AppSpacing.xs;

  /// Full height, gaps included.
  static const double height =
      _gapAbove + AppSizes.draggableSheetHandleHeight + _gapBelow;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme.bottomSheetTheme;
    return Padding(
      padding: const EdgeInsets.only(top: _gapAbove, bottom: _gapBelow),
      child: Center(
        child: SizedBox.fromSize(
          size: const Size(
            AppSizes.draggableSheetHandleWidth,
            AppSizes.draggableSheetHandleHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.dragHandleColor,
              borderRadius: AppRadius.rFull,
            ),
          ),
        ),
      ),
    );
  }
}
