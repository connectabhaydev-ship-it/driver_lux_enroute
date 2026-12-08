import 'package:material_ui/material_ui.dart';

import '../../tokens/app_elevation.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_text_styles.dart';

@immutable
abstract final class CustomDialogTheme {
  const CustomDialogTheme._();

  static DialogThemeData light(ColorScheme colors) => DialogThemeData(
    backgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: AppElevation.dialog,
    insetPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.lg,
    ),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.dialog),
    titleTextStyle: AppTextStyles.heading2.copyWith(color: colors.onSurface),
    contentTextStyle: AppTextStyles.body.copyWith(color: colors.onSurface),
  );
}
