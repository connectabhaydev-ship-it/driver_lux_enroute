import 'package:material_ui/material_ui.dart';

import '../../tokens/app_opacity.dart';
import '../../tokens/app_text_styles.dart';

@immutable
abstract final class CustomTabBarTheme {
  const CustomTabBarTheme._();

  static TabBarThemeData light(ColorScheme colors) => TabBarThemeData(
    labelColor: colors.primary,
    unselectedLabelColor: colors.onSurface.withValues(
      alpha: AppOpacity.mediumEmphasis,
    ),
    labelStyle: AppTextStyles.smallText,
    unselectedLabelStyle: AppTextStyles.body,
    indicatorColor: colors.primary,
    indicatorSize: TabBarIndicatorSize.label,
    dividerColor: colors.outlineVariant,
  );
}
