import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';

/// Draws a small speech-bubble chip ("PICKUP", with the address below when given) as a
/// marker image, so a map label stays
/// visible and moves with the map. The chip sits [bottomInset] above the
/// image's bottom edge; anchor the marker at its bottom centre.
@immutable
abstract final class MapLabelBitmap {
  const MapLabelBitmap._();

  /// Room around the chip for its shadow.
  static const double _margin = AppSpacing.xs;

  /// Logical size of the image [render] draws for [text] (and [detail]);
  /// lets the map keep room for the chip before it is drawn.
  static Size measure({
    required String text,
    required TextStyle style,
    required double bottomInset,
    required TextScaler textScaler,
    String? detail,
    TextStyle? detailStyle,
  }) {
    final lines = _Lines(text, style, detail, detailStyle, textScaler);
    final size = _imageSize(lines.chipSize, bottomInset);
    lines.dispose();
    return size;
  }

  /// Height and half-width of the bubble's arrow pointing at the pin.
  static const double _arrow = AppSpacing.sm;

  static Size _imageSize(Size chip, double bottomInset) => Size(
    chip.width + _margin * 2,
    chip.height + _margin + _arrow + bottomInset,
  );

  /// The bubble: the chip's rounded rect with the arrow under its centre.
  static Path _bubble(RRect rect) {
    final mid = rect.center.dx;
    final arrow = Path()
      ..moveTo(mid - _arrow, rect.bottom - AppSizes.borderThin)
      ..lineTo(mid, rect.bottom + _arrow)
      ..lineTo(mid + _arrow, rect.bottom - AppSizes.borderThin)
      ..close();
    return Path.combine(PathOperation.union, Path()..addRRect(rect), arrow);
  }

  static Future<BitmapDescriptor> render({
    required String text,
    required TextStyle style,
    required Color background,
    required Color shadow,
    Color? border,
    required double bottomInset,
    required double pixelRatio,
    required TextScaler textScaler,
    String? detail,
    TextStyle? detailStyle,
  }) async {
    final lines = _Lines(text, style, detail, detailStyle, textScaler);
    final chip = lines.chipSize;
    final size = _imageSize(chip, bottomInset);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    final rect = RRect.fromRectAndRadius(
      const Offset(_margin, _margin) & chip,
      lines.detail == null ? AppRadius.radiusFull : AppRadius.radiusMd,
    );
    final bubble = _bubble(rect);
    canvas
      ..drawShadow(bubble, shadow, AppElevation.level1, false)
      ..drawPath(bubble, Paint()..color = background);
    if (border != null) {
      canvas.drawPath(
        _bubble(rect.deflate(AppSizes.borderThin / 2)),
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.borderThin,
      );
    }
    lines
      ..paint(canvas, const Offset(_margin, _margin))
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

/// The chip's text: the caption on one line, then the optional detail
/// (e.g. the address) on up to [AppConstants.mapLabelAddressMaxLines] lines, both
/// centred inside the chip's padding.
class _Lines {
  _Lines(
    String text,
    TextStyle style,
    String? detail,
    TextStyle? detailStyle,
    TextScaler textScaler,
  ) : title = _painter(text, style, 1, textScaler),
      detail = detail == null || detail.isEmpty
          ? null
          : _painter(
              detail,
              detailStyle ?? style,
              AppConstants.mapLabelAddressMaxLines,
              textScaler,
            );

  final TextPainter title;
  final TextPainter? detail;

  static TextPainter _painter(
    String text,
    TextStyle style,
    int maxLines,
    TextScaler textScaler,
  ) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
    textWidthBasis: TextWidthBasis.longestLine,
    textScaler: textScaler,
    maxLines: maxLines,
    ellipsis: AppStrings.ellipsis,
  )..layout(maxWidth: AppSizes.mapLabelMaxWidth);

  /// Chip padding: wider and taller once the detail makes it a card.
  EdgeInsets get _padding => detail == null
      ? const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        )
      : const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        );

  Size get chipSize {
    final d = detail;
    final width = math.max(title.width, d?.width ?? 0);
    final height = title.height + (d == null ? 0 : AppSpacing.xxs + d.height);
    return _padding.inflateSize(Size(width, height));
  }

  /// Paints both lines centred in the chip, with equal padding all round.
  void paint(Canvas canvas, Offset origin) {
    final at = origin + _padding.topLeft;
    final width = chipSize.width - _padding.horizontal;
    title.paint(canvas, at + Offset((width - title.width) / 2, 0));
    final d = detail;
    if (d == null) return;
    d.paint(
      canvas,
      at + Offset((width - d.width) / 2, title.height + AppSpacing.xxs),
    );
  }

  void dispose() {
    title.dispose();
    detail?.dispose();
  }
}
