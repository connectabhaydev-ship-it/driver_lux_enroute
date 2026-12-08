import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Large drag handle of `AppDraggableSheet` (design: centred black pill,
/// 134 × 4). Modal sheets keep the theme's smaller handle.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme.bottomSheetTheme;
    return Center(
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
    );
  }
}
