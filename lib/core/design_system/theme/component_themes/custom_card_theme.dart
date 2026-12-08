import 'package:material_ui/material_ui.dart';

import '../../tokens/app_elevation.dart';
import '../../tokens/app_radius.dart';

@immutable
abstract final class CustomCardTheme {
  const CustomCardTheme._();

  static CardThemeData light(ColorScheme colors) => CardThemeData(
    color: colors.surface,
    surfaceTintColor: Colors.transparent,
    shadowColor: colors.shadow,
    elevation: AppElevation.card,
    margin: EdgeInsets.zero,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
  );
}
