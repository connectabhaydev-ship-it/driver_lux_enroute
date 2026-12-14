import 'package:flutter/painting.dart';
import 'package:meta/meta.dart';

import 'app_fonts.dart';
import 'app_sizes.dart';

/// Typography from the stylesheet (Poppins).
///
/// Styles carry **no colour** — colour comes from the theme, so they work
/// in light and dark mode. In widgets prefer the theme roles they are mapped to:
///
/// | Stylesheet  | Size / weight | Theme role (`context.text.…`)          |
/// |-------------|---------------|----------------------------------------|
/// | Display     | 36 / 600      | `displaySmall` (booking confirmation)  |
/// | Heading 1   | 28 / 500      | `headlineLarge`                        |
/// | Heading 2   | 20 / 600      | `headlineSmall`                        |
/// | Large Text  | 16 / 500      | `titleLarge`, `titleMedium`            |
/// | Body        | 14 / 400      | `bodyLarge`, `bodyMedium`              |
/// | Small Text  | 14 / 500      | `labelLarge` (buttons, labels, tabs)   |
/// | Caption     | 12 / 400      | `bodySmall` (rich-text links)          |
/// | Caption Med | 12 / 500      | `labelMedium` (trip card date, status, link) |
///
/// Sizes above Body are one step below the stylesheet (developer request,
/// 2026-12-11): 32 → 28, 24 → 20, 18 → 16, button 16 → 14.
///
/// Letter spacing is 0 except Caption (the stylesheet specifies none; Material's defaults
/// would add tracking). A style without a line height gets Material's when it
/// is read from its theme role (Body: 20px), Poppins' own when used directly.
@immutable
abstract final class AppTextStyles {
  const AppTextStyles._();

  /// Line height 100% (design "line-height: 100%"), for `copyWith(height: …)`.
  static const double solidLineHeight = 1;

  /// Field text line height 20px at 14px. Poppins glyphs need 1.4; a tighter
  /// line is cropped wherever it is clipped (ellipsis, scrolling, rotating hint).
  static const double inputLineHeight = AppSizes.inputTextLine / 14;

  /// Caption line height 18px at 12px (design "line-height: 18px").
  static const double captionRelaxedLineHeight = 18 / 12;

  /// Line height 140% (design "line-height: 140%").
  static const double captionMediumLineHeight = 1.4;

  /// Display (design: 40 / 600, line height 50px, letter spacing 0), e.g.
  /// "Your SUV Ride is booked.". One step below the design like the other
  /// headings: 36, same 125% line height.
  static const TextStyle display = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 36,
    fontWeight: AppFonts.semiBold,
    height: 45 / 36,
    letterSpacing: 0,
  );

  static const TextStyle heading1 = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 28,
    fontWeight: AppFonts.medium,
    letterSpacing: 0,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 20,
    fontWeight: AppFonts.semiBold,
    letterSpacing: 0,
  );

  static const TextStyle largeText = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 16,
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

  /// Text field value and hint (design: 14 / 500, letter spacing 0, leading
  /// trim to cap height). The line is 20px, not the design's 100%, so glyphs
  /// are never cropped; [AppSpacing.input] keeps the field at 52. The even
  /// leading distribution keeps the glyphs centred in the line box.
  static const TextStyle input = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: inputLineHeight,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
  );

  /// Button label (14 / 500, line height 38px).
  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: 38 / 14,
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
