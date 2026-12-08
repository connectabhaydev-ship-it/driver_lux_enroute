import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';

/// Draws a small chip ("PICKUP") as a marker image, so a map label stays
/// visible and moves with the map. The chip sits [bottomInset] above the
/// image's bottom edge; anchor the marker at its bottom centre.
@immutable
abstract final class MapLabelBitmap {
  const MapLabelBitmap._();

  /// Room around the chip for its shadow.
  static const double _margin = AppSpacing.xs;

  /// Logical size of the image [render] draws for [text]; lets the map keep
  /// room for the chip before it is drawn.
  static Size measure({
    required String text,
    required TextStyle style,
    required double bottomInset,
    required TextScaler textScaler,
  }) {
    final painter = _painter(text, style, textScaler);
    final size = _imageSize(_chipSize(painter), bottomInset);
    painter.dispose();
    return size;
  }

  static TextPainter _painter(
    String text,
    TextStyle style,
    TextScaler textScaler,
  ) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
    ellipsis: AppStrings.ellipsis,
  )..layout(maxWidth: AppSizes.mapLabelMaxWidth);

  static Size _chipSize(TextPainter painter) => Size(
    painter.width + AppSpacing.sm * 2,
    painter.height + AppSpacing.xxs * 2,
  );

  static Size _imageSize(Size chip, double bottomInset) =>
      Size(chip.width + _margin * 2, chip.height + _margin + bottomInset);

  static Future<BitmapDescriptor> render({
    required String text,
    required TextStyle style,
    required Color background,
    required Color shadow,
    required double bottomInset,
    required double pixelRatio,
    required TextScaler textScaler,
  }) async {
    final painter = _painter(text, style, textScaler);
    final chip = _chipSize(painter);
    final size = _imageSize(chip, bottomInset);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    final rect = RRect.fromRectAndRadius(
      const Offset(_margin, _margin) & chip,
      AppRadius.radiusFull,
    );
    canvas
      ..drawShadow(Path()..addRRect(rect), shadow, AppElevation.level1, false)
      ..drawRRect(rect, Paint()..color = background);
    painter
      ..paint(
        canvas,
        const Offset(_margin + AppSpacing.sm, _margin + AppSpacing.xxs),
      )
      ..dispose();

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * pixelRatio).ceil(),
      (size.height * pixelRatio).ceil(),
    );
    picture.dispose();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return BytesMapBitmap(
        bytes!.buffer.asUint8List(),
        imagePixelRatio: pixelRatio,
      );
    } finally {
      image.dispose();
    }
  }
}
