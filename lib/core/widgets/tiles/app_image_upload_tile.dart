import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// Image card for a document or photo (design: Vehicle Details). Empty: a
/// dashed box with a camera, "Choose Image" and "Tap to upload". Filled: the
/// image ([imagePath] is a local file, [imageUrl] an uploaded one). Tapping
/// either calls [onTap] (pick or replace). The title above is a `FieldTitle`
/// placed by the screen.
class AppImageUploadTile extends StatelessWidget {
  const AppImageUploadTile({
    required this.onTap,
    required this.semanticLabel,
    this.imagePath,
    this.imageUrl,
    super.key,
  });

  final VoidCallback? onTap;

  /// What the card holds ("Driving License"), for screen readers.
  final String semanticLabel;

  /// A picked local file; wins over [imageUrl].
  final String? imagePath;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    final url = imageUrl;
    final Widget content;
    if (path != null && path.isNotEmpty) {
      content = UniversalImage(
        path: path,
        sourceType: ImageSourceType.file,
        fit: BoxFit.cover,
        borderRadius: AppRadius.rLg,
      );
    } else if (url != null && url.isNotEmpty) {
      content = UniversalImage.network(url, borderRadius: AppRadius.rLg);
    } else {
      content = const _EmptyUploadBox();
    }
    return PressableContainer(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: SizedBox(
        height: AppSizes.imageUploadTileHeight,
        width: double.infinity,
        child: content,
      ),
    );
  }
}

class _EmptyUploadBox extends StatelessWidget {
  const _EmptyUploadBox();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      painter: _DashedBorderPainter(color: colors.outlineVariant),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: AppRadius.rLg,
        ),
        child: Center(
          child: Padding(
            padding: AppSpacing.allSm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.imageUploadIconBox,
                    child: Center(
                      child: UniversalImage(
                        path: Assets.svgs.camera.path,
                        width: AppSizes.iconSm,
                        height: AppSizes.iconSm,
                      ),
                    ),
                  ),
                ),
                AppSpacing.vGapSm,
                Text(
                  context.l10n.kChooseImage,
                  style: context.text.labelMedium,
                ),
                Text(
                  context.l10n.kTapToUpload,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded dashed outline (Flutter has no dashed `Border`).
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.borderThin;
    final outline = Path()
      ..addRRect(
        AppRadius.rLg.toRRect(
          (Offset.zero & size).deflate(AppSizes.borderThin / 2),
        ),
      );
    for (final PathMetric metric in outline.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + AppSizes.uploadDash),
          paint,
        );
        distance += AppSizes.uploadDash + AppSizes.uploadDashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
