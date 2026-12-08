import 'package:flutter/widgets.dart';

/// Elevation levels (dp) — Material 3 elevation scale.
///
/// Prefer the `elevation:` of Material widgets (Card, AppBar, Dialog …),
/// which renders M3 tonal surfaces + shadows from the theme. For custom
/// containers use [shadows] with the theme's shadow colour:
/// `BoxDecoration(boxShadow: AppElevation.shadows(AppElevation.level1, context.colors.shadow))`.
@immutable
abstract final class AppElevation {
  const AppElevation._();

  // ── Scale ──
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 8;
  static const double level5 = 12;

  // ── Semantic (M3 component defaults) ──
  static const double card = level1;
  static const double appBarScrolled = level2;
  static const double navigationBar = level2;
  static const double menu = level2;
  static const double fab = level3;
  static const double dialog = level3;
  static const double bottomSheet = level1;

  /// Soft two-layer shadow (key + ambient) approximating [elevation] dp.
  /// [color] comes from the theme (`colorScheme.shadow`); no colour is
  /// hard-coded here.
  static List<BoxShadow> shadows(double elevation, Color color) {
    if (elevation <= 0) return const [];
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.15),
        offset: Offset(0, elevation * 0.5),
        blurRadius: elevation * 1.5,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.08),
        offset: Offset(0, elevation),
        blurRadius: elevation * 3,
        spreadRadius: elevation * 0.25,
      ),
    ];
  }

  /// Soft coloured glow under an icon box (design: settings row icon,
  /// x 0 · y 4 · blur 14 · 15 %). [color] comes from the theme.
  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.15),
      offset: const Offset(0, 4),
      blurRadius: 14,
    ),
  ];
}
