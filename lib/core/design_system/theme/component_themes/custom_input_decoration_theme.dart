import 'package:material_ui/material_ui.dart';

import '../../tokens/app_opacity.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_text_styles.dart';

/// Filled pill fields (52 high) on the muted surface with a 1px light
/// outline; accent (yellow), thicker outline on focus; the same accent
/// red (error) outline and message on error (design: text fields).
@immutable
abstract final class CustomInputDecorationTheme {
  const CustomInputDecorationTheme._();

  static InputDecorationThemeData light(ColorScheme colors) {
    OutlineInputBorder border([
      Color? color,
      double width = AppSizes.borderThin,
    ]) => OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );

    final hint = colors.onSurface.withValues(alpha: AppOpacity.mediumEmphasis);
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      contentPadding: AppSpacing.input,
      border: border(),
      enabledBorder: border(colors.outlineVariant),
      disabledBorder: border(colors.outlineVariant),
      focusedBorder: border(colors.tertiary, AppSizes.focusOutline),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error, AppSizes.focusOutline),
      hintStyle: AppTextStyles.input.copyWith(color: hint),
      labelStyle: AppTextStyles.body.copyWith(color: hint),
      floatingLabelStyle: AppTextStyles.smallText.copyWith(
        color: colors.onSurface,
      ),
      errorStyle: AppTextStyles.body.copyWith(color: colors.error),
      errorMaxLines: 3,
      prefixIconColor: hint,
      suffixIconColor: hint,
    );
  }
}
