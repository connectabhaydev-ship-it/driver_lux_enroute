import 'package:flutter/painting.dart';
import 'package:meta/meta.dart';

/// Colour tokens from the Lux Enroute stylesheet.
///
/// Two layers:
/// 1. **Palette** — the 6 design colours, named by hue. Do not use in UI.
/// 2. **Semantic** — what a colour means (primary, error, surface …). Use
///    these, or better the theme (`context.colors.primary`), so a palette
///    change never touches widgets.
@immutable
abstract final class AppColors {
  const AppColors._();

  // ── Palette (stylesheet) ──
  static const Color black = Color(0xFF0F0F0F);
  static const Color green = Color(0xFF34C759);
  static const Color lightGray = Color(0xFFF7F7F7);
  static const Color yellow = Color(0xFFFBBB00);
  static const Color red = Color(0xFFFF383C);
  static const Color white = Color(0xFFFFFFFF);

  // ── Semantic ──

  /// Brand / main actions (filled buttons, selected states, key text).
  static const Color primary = black;
  static const Color onPrimary = white;

  /// Positive status, confirmations, "on" toggles.
  static const Color success = green;
  static const Color onSuccess = white;

  /// Warnings, pending states, rating stars.
  static const Color warning = yellow;
  static const Color onWarning = black;

  /// Errors, destructive actions, validation messages.
  static const Color error = red;
  static const Color onError = white;

  /// Screen background.
  static const Color background = white;

  /// Cards, sheets, dialogs.
  static const Color surface = white;

  /// Filled inputs, chips, grouped / secondary surfaces.
  static const Color surfaceMuted = lightGray;

  /// Splash background: the provided launcher icon's own black, so the icon
  /// blends in with no visible square (matches flutter_native_splash.yaml).
  static const Color splashBackground = Color(0xFF000000);

  /// Text and icons on background / surface.
  static const Color textPrimary = black;
}
