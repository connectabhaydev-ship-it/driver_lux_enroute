import 'package:material_ui/material_ui.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';

@immutable
abstract final class CustomBottomSheetTheme {
  const CustomBottomSheetTheme._();

  static BottomSheetThemeData light(ColorScheme colors) => BottomSheetThemeData(
    backgroundColor: colors.surface,
    modalBackgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    showDragHandle: true,
    dragHandleColor: colors.onSurface,
    dragHandleSize: const Size(
      AppSizes.bottomSheetDragHandleWidth,
      AppSizes.bottomSheetDragHandleHeight,
    ),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
  );
}
