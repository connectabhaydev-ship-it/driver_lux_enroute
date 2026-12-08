import 'package:material_ui/material_ui.dart';

/// "On" uses the success colour (green); "off" uses the muted surface.
@immutable
abstract final class CustomSwitchTheme {
  const CustomSwitchTheme._();

  static SwitchThemeData light(
    ColorScheme colors, {
    required Color activeColor,
  }) => SwitchThemeData(
    thumbColor: WidgetStatePropertyAll(colors.surface),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? activeColor
          : colors.surfaceContainerHighest,
    ),
    trackOutlineColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? Colors.transparent
          : colors.outlineVariant,
    ),
  );
}
