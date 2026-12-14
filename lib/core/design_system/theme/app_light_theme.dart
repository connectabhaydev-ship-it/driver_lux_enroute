import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_fonts.dart';
import '../tokens/app_opacity.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_text_styles.dart';
import 'component_themes/custom_app_bar_theme.dart';
import 'component_themes/custom_bottom_sheet_theme.dart';
import 'component_themes/custom_button_theme.dart';
import 'component_themes/custom_card_theme.dart';
import 'component_themes/custom_date_picker_theme.dart';
import 'component_themes/custom_dialog_theme.dart';
import 'component_themes/custom_input_decoration_theme.dart';
import 'component_themes/custom_switch_theme.dart';
import 'component_themes/custom_tab_bar_theme.dart';

/// Light theme built only from the stylesheet palette and tokens.
@immutable
abstract final class AppLightTheme {
  const AppLightTheme._();

  /// Every Material colour role mapped to the 6-colour palette. Roles the
  /// stylesheet has no colour for (outlines) are derived from black with the
  /// M3 opacity tokens instead of inventing new hex values.
  static final ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primary,
    onPrimaryContainer: AppColors.onPrimary,
    secondary: AppColors.success,
    onSecondary: AppColors.onSuccess,
    tertiary: AppColors.warning,
    onTertiary: AppColors.onWarning,
    error: AppColors.error,
    onError: AppColors.onError,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textPrimary.withValues(
      alpha: AppOpacity.mediumEmphasis,
    ),
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.white,
    surfaceContainer: AppColors.surfaceMuted,
    surfaceContainerHigh: AppColors.surfaceMuted,
    surfaceContainerHighest: AppColors.surfaceMuted,
    outline: AppColors.black.withValues(alpha: AppOpacity.disabledContent),
    outlineVariant: AppColors.black.withValues(
      alpha: AppOpacity.disabledContainer,
    ),
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.black,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.white,
    surfaceTint: Colors.transparent,
  );

  /// Stylesheet styles mapped to Material text roles (see [AppTextStyles]).
  /// Roles the stylesheet does not define keep Material sizes in Poppins.
  static const TextTheme _textTheme = TextTheme(
    displaySmall: AppTextStyles.display,
    headlineLarge: AppTextStyles.heading1,
    headlineSmall: AppTextStyles.heading2,
    titleLarge: AppTextStyles.largeText,
    titleMedium: AppTextStyles.largeText,
    bodyLarge: AppTextStyles.body,
    bodyMedium: AppTextStyles.body,
    bodySmall: AppTextStyles.caption,
    labelLarge: AppTextStyles.smallText,
    labelMedium: AppTextStyles.captionMedium,
  );

  static ThemeData get theme {
    final colors = colorScheme;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: AppFonts.primary,
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme
          .merge(_textTheme)
          .apply(bodyColor: colors.onSurface, displayColor: colors.onSurface),
      appBarTheme: CustomAppBarTheme.light(colors),
      inputDecorationTheme: CustomInputDecorationTheme.light(colors),
      // Accent (yellow) cursor and handles in every text field.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.tertiary,
        selectionHandleColor: colors.tertiary,
        selectionColor: colors.tertiary.withValues(
          alpha: AppOpacity.mediumEmphasis,
        ),
      ),
      dialogTheme: CustomDialogTheme.light(colors),
      switchTheme: CustomSwitchTheme.light(
        colors,
        activeColor: AppColors.success,
      ),
      tabBarTheme: CustomTabBarTheme.light(colors),
      filledButtonTheme: CustomButtonTheme.filled(colors),
      elevatedButtonTheme: CustomButtonTheme.elevated(colors),
      outlinedButtonTheme: CustomButtonTheme.outlined(colors),
      textButtonTheme: CustomButtonTheme.text(colors),
      cardTheme: CustomCardTheme.light(colors),
      datePickerTheme: CustomDatePickerTheme.light(colors),
      bottomSheetTheme: CustomBottomSheetTheme.light(colors),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: AppSizes.dividerThickness,
        space: AppSizes.dividerThickness,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.primary),
      // Page transitions for every route (GoRoute pages read this):
      // Material "fade forwards" on Android, native slide on iOS.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
