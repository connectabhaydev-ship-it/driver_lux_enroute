import 'package:flutter/painting.dart';
import 'package:meta/meta.dart';

import 'app_fonts.dart';

/// Typography from the stylesheet (Poppins).
///
/// Styles carry **no colour** — colour comes from the theme, so they work
/// in light and dark mode. In widgets prefer the theme roles they are mapped to:
///
/// | Stylesheet  | Size / weight | Theme role (`context.text.…`)          |
/// |-------------|---------------|----------------------------------------|
/// | Heading 1   | 32 / 500      | `headlineLarge`                        |
/// | Heading 2   | 24 / 600      | `headlineSmall`                        |
/// | Large Text  | 18 / 500      | `titleLarge`, `titleMedium`            |
/// | Body        | 14 / 400      | `bodyLarge`, `bodyMedium`              |
/// | Small Text  | 14 / 500      | `labelLarge` (buttons, labels, tabs)   |
/// | Caption     | 12 / 400      | `bodySmall` (rich-text links)          |
/// | Caption Med | 12 / 500      | `labelMedium` (trip card date, status, link) |
///
/// Letter spacing is 0 except Caption (the stylesheet specifies none; Material's defaults
/// would add tracking). Line height uses Poppins' own metrics.
@immutable
abstract final class AppTextStyles {
  const AppTextStyles._();

  /// Line height 100% (design "line-height: 100%"), for `copyWith(height: …)`.
  static const double solidLineHeight = 1;

  /// Caption line height 18px at 12px (design "line-height: 18px").
  static const double captionRelaxedLineHeight = 18 / 12;

  /// Line height 140% (design "line-height: 140%").
  static const double captionMediumLineHeight = 1.4;

  static const TextStyle heading1 = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 32,
    fontWeight: AppFonts.medium,
    letterSpacing: 0,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 24,
    fontWeight: AppFonts.semiBold,
    letterSpacing: 0,
  );

  static const TextStyle largeText = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 18,
    fontWeight: AppFonts.medium,
    letterSpacing: 0,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: AppFonts.regular,
    letterSpacing: 0,
  );

  static const TextStyle smallText = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: AppFonts.medium,
    letterSpacing: 0,
  );

  /// Text field value and hint (design: 14 / 500, line height 100%,
  /// letter spacing 0, leading trim to cap height). The even leading
  /// distribution keeps the glyphs centred in the 100% line box, matching
  /// the design's cap-height trim.
  static const TextStyle input = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: solidLineHeight,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
  );

  /// Button label (design: 16 / 500, line height 38px).
  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 16,
    fontWeight: AppFonts.medium,
    height: 38 / 16,
    letterSpacing: 0,
  );

  /// Caption (design: 12 / 400, line height 100%, letter spacing -0.5),
  /// e.g. "Don't have an account? Sign Up".
  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: solidLineHeight,
    letterSpacing: -0.5,
  );

  /// Caption, relaxed (design: 12 / 400, line height 18px, letter spacing 0),
  /// e.g. the checkbox label "I agree to the Terms …".
  static const TextStyle captionRelaxed = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: captionRelaxedLineHeight,
    letterSpacing: 0,
  );

  /// Caption, medium (design: 12 / 500, line height 140%, letter spacing 0),
  /// e.g. trip card date, status and "View trip details".
  static const TextStyle captionMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 12,
    fontWeight: AppFonts.medium,
    height: captionMediumLineHeight,
    letterSpacing: 0,
  );
}
