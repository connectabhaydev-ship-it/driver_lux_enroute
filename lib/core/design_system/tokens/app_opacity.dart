import 'package:meta/meta.dart';

/// Opacity values — Material 3 state-layer and disabled-state opacities.
/// Use with a theme colour: `context.colors.onSurface.withValues(alpha: AppOpacity.disabledContent)`.
@immutable
abstract final class AppOpacity {
  const AppOpacity._();

  // ── State layers (overlay on top of a component) ──
  static const double hover = 0.08;
  static const double focus = 0.10;
  static const double pressed = 0.10;
  static const double dragged = 0.16;

  // ── Disabled ──
  static const double disabledContent = 0.38;
  static const double disabledContainer = 0.12;

  // ── Other ──

  /// Modal barrier / scrim behind dialogs and sheets.
  static const double scrim = 0.32;

  /// Secondary / hint text emphasis.
  static const double mediumEmphasis = 0.60;

  /// Text at half emphasis (design: white at 50% over the welcome photo).
  static const double halfEmphasis = 0.50;

  /// Inactive bottom nav tab icon (design: white at 50% on the black bar).
  static const double inactiveNavIcon = 0.50;

  /// Frosted surface behind the floating bottom nav (content blurs through).
  static const double frostedSurface = 0.60;

  /// Faint tint of the text colour over a surface (circle button gradient start).
  static const double faintTint = 0.06;

  /// Tone-tinted container fill (toast background over the surface).
  static const double toneContainer = 0.08;

  /// Soft tint behind a badge icon (design: avatar edit badge).
  static const double badgeTint = 0.16;

  /// Soft tone border around a tone-tinted container.
  static const double toneBorder = 0.24;

  /// Fully see-through (keeps layout, e.g. the not-yet-typed part of `TypewriterText`).
  /// Fully visible (the bright end of a pulse).
  static const double opaque = 1;

  static const double invisible = 0;
}
