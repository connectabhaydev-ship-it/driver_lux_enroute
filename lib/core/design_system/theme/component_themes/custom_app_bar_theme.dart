import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tokens/app_text_styles.dart';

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
    systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
    ),
  );
}
