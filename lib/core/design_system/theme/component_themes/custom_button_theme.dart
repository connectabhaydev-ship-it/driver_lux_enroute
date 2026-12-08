import 'package:material_ui/material_ui.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_text_styles.dart';

/// Filled / elevated = primary (black) pill; outlined = primary border;
/// text = primary label. All at least the 48 dp touch target.
@immutable
abstract final class CustomButtonTheme {
  const CustomButtonTheme._();

  static const Size _minimumSize = Size(
    AppSizes.minTouchTarget,
    AppSizes.minTouchTarget,
  );
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );
  static const OutlinedBorder _shape = RoundedRectangleBorder(
    borderRadius: AppRadius.button,
  );

  static FilledButtonThemeData filled(ColorScheme colors) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: _minimumSize,
          padding: _padding,
          shape: _shape,
          textStyle: AppTextStyles.smallText,
        ),
      );

  static ElevatedButtonThemeData elevated(ColorScheme colors) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 0,
          minimumSize: _minimumSize,
          padding: _padding,
          shape: _shape,
          textStyle: AppTextStyles.smallText,
        ),
      );

  static OutlinedButtonThemeData outlined(ColorScheme colors) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: AppSizes.borderThin),
          minimumSize: _minimumSize,
          padding: _padding,
          shape: _shape,
          textStyle: AppTextStyles.smallText,
        ),
      );

  static TextButtonThemeData text(ColorScheme colors) => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: colors.primary,
      minimumSize: _minimumSize,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      shape: _shape,
      textStyle: AppTextStyles.smallText,
    ),
  );
}
