import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// Image card for a document or photo (design: Vehicle Details). Empty: a
/// dashed box with a camera, "Choose Image" and "Tap to upload"; tapping
/// calls [onTap] (pick). Filled: the image ([imagePath] is a local file,
/// [imageUrl] an uploaded one); tapping toggles a dark overlay with a bin
/// button that calls [onDelete]. Same behaviour on every screen. The title
/// above is a `FieldTitle` placed by the screen.
class AppImageUploadTile extends StatefulWidget {
  const AppImageUploadTile({
    required this.onTap,
    required this.onDelete,
    required this.semanticLabel,
    this.imagePath,
    this.imageUrl,
    this.deleteKey,
    super.key,
  });

  /// Picks an image into the empty card. Null disables the card (e.g. while
  /// submitting), including the bin button.
  final VoidCallback? onTap;

  /// What the card holds ("Driving License"), for screen readers.
  final String semanticLabel;

  /// A picked local file; wins over [imageUrl].
  final String? imagePath;
  final String? imageUrl;

  /// Removes the image (the bin button on a filled card).
  final VoidCallback onDelete;

  /// Widget key of the bin button.
  final Key? deleteKey;

  @override
  State<AppImageUploadTile> createState() => _AppImageUploadTileState();
}

class _AppImageUploadTileState extends State<AppImageUploadTile> {
  /// Purely visual: whether the delete overlay is open.
  final _showDelete = ValueNotifier<bool>(false);

  @override
  void didUpdateWidget(AppImageUploadTile old) {
    super.didUpdateWidget(old);
    // A new or removed image closes the overlay.
    if (old.imagePath != widget.imagePath || old.imageUrl != widget.imageUrl) {
      _showDelete.value = false;
    }
  }

  @override
  void dispose() {
    _showDelete.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.imagePath;
    final url = widget.imageUrl;
    final Widget? image;
    if (path != null && path.isNotEmpty) {
      image = UniversalImage(
        path: path,
        sourceType: ImageSourceType.file,
        fit: BoxFit.cover,
        borderRadius: AppRadius.rLg,
      );
    } else if (url != null && url.isNotEmpty) {
      image = UniversalImage.network(url, borderRadius: AppRadius.rLg);
    } else {
      image = null;
    }
    final onTap = widget.onTap;
    final onDelete = widget.onDelete;
    final canDelete = image != null && onTap != null;
    return PressableContainer(
      onTap: image == null
          ? onTap
          : canDelete
          ? () => _showDelete.value = !_showDelete.value
          : null,
      semanticLabel: widget.semanticLabel,
      child: SizedBox(
        height: AppSizes.imageUploadTileHeight,
        width: double.infinity,
        child: image == null
            ? const _EmptyUploadBox()
            : Stack(
                fit: StackFit.expand,
                children: [
                  image,
                  if (canDelete)
                    ValueListenableBuilder<bool>(
                      valueListenable: _showDelete,
                      builder: (context, show, _) => show
                          ? _DeleteOverlay(
                              buttonKey: widget.deleteKey,
                              onDelete: () {
                                _showDelete.value = false;
                                onDelete();
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Darkens the image and shows a round bin button in the top-right corner.
class _DeleteOverlay extends StatelessWidget {
  const _DeleteOverlay({required this.onDelete, this.buttonKey});

  final VoidCallback onDelete;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = context.l10n.kRemove;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.scrim.withValues(alpha: AppOpacity.halfEmphasis),
        borderRadius: AppRadius.rLg,
      ),
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: Padding(
          padding: AppSpacing.allSm,
          child: PressableContainer(
            key: buttonKey,
            onTap: onDelete,
            tooltip: label,
            semanticLabel: label,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withValues(
                  alpha: AppOpacity.halfEmphasis,
                ),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: AppSizes.imageUploadIconBox,
                child: Center(
                  child: UniversalImage(
                    path: Assets.svgs.bin.path,
                    width: AppSizes.iconSm,
                    height: AppSizes.iconSm,
                    color: colors.surface,
                  ),
                ),
              ),
            ),
          ),
        ),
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
