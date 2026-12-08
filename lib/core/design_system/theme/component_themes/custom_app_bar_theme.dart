import 'package:material_ui/material_ui.dart';

import '../../tokens/app_text_styles.dart';
import '../app_system_ui.dart';

@immutable
abstract final class CustomAppBarTheme {
  const CustomAppBarTheme._();

  static AppBarTheme light(ColorScheme colors) => AppBarTheme(
    backgroundColor: colors.surface,
    foregroundColor: colors.onSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    titleTextStyle: AppTextStyles.largeText.copyWith(color: colors.onSurface),
    iconTheme: IconThemeData(color: colors.onSurface),
    systemOverlayStyle: AppSystemUi.dark,
  );
}
