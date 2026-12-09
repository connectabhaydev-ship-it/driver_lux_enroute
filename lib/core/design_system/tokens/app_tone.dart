import 'package:material_ui/material_ui.dart';

/// Semantic colour of statuses and banners, mapped onto the stylesheet
/// palette through the theme. No extra colours: trip statuses use these four
/// (assigned = neutral, pending = warning, completed = success, cancelled = error).
enum AppTone {
  /// Gray: driver assigned, neutral states.
  neutral,

  /// Informational (gray until a blue is added to the stylesheet).
  info,

  /// Green: completed, confirmed.
  success,

  /// Yellow: driver pending, needs attention.
  warning,

  /// Red: cancelled, failed.
  error,

  /// Black: solid dark chips on light surfaces (rider rating pill).
  inverse;

  Color color(ColorScheme colors) => switch (this) {
    AppTone.neutral || AppTone.info => colors.onSurfaceVariant,
    AppTone.success => colors.secondary,
    AppTone.warning => colors.tertiary,
    AppTone.error => colors.error,
    AppTone.inverse => colors.inverseSurface,
  };

  /// Readable text on a light tint of [color] (badges): yellow text is too
  /// faint there, so warning uses the normal text colour.
  Color textColor(ColorScheme colors) => switch (this) {
    AppTone.warning || AppTone.inverse => colors.onSurface,
    _ => color(colors),
  };

  /// Readable text on a solid [color] fill (filled badges).
  Color onColor(ColorScheme colors) => switch (this) {
    AppTone.neutral || AppTone.info => colors.surface,
    AppTone.success => colors.onSecondary,
    AppTone.warning => colors.onTertiary,
    AppTone.error => colors.onError,
    AppTone.inverse => colors.onInverseSurface,
  };
}
