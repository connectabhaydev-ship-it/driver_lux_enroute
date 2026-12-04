import 'package:flutter/widgets.dart';

import '../../../generated/fonts.gen.dart';

/// Font family and weights from the stylesheet (Poppins, bundled in
/// `assets/fonts/poppins/` — 400, 500, 600 and 700 are shipped).
@immutable
abstract final class AppFonts {
  const AppFonts._();

  static const String primary = FontFamily.poppins;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}
