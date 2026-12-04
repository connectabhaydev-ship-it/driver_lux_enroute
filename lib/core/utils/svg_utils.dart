import 'package:flutter/widgets.dart';

@immutable
abstract final class SvgUtils {
  const SvgUtils._();

  /// Tints an SVG: `SvgPicture.asset(path, colorFilter: SvgUtils.colorFilter(c))`.
  static ColorFilter colorFilter(
    Color color, [
    BlendMode blendMode = BlendMode.srcIn,
  ]) => ColorFilter.mode(color, blendMode);
}
