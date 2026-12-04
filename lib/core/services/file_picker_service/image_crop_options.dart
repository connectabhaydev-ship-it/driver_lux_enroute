import 'package:meta/meta.dart';

import '../../enums/image_crop_shape.dart';

/// How a picked image is cropped and compressed.
@immutable
class ImageCropOptions {
  const ImageCropOptions({
    this.shape = ImageCropShape.rectangle,
    this.aspectRatioX,
    this.aspectRatioY,
    this.maxDimension = defaultMaxDimension,
    this.quality = defaultQuality,
  });

  /// Square, round frame (profile photo).
  const ImageCropOptions.avatar()
    : shape = ImageCropShape.circle,
      aspectRatioX = 1,
      aspectRatioY = 1,
      maxDimension = avatarMaxDimension,
      quality = defaultQuality;

  /// Longest side, in pixels, of a picked / cropped image.
  static const int defaultMaxDimension = 1600;
  static const int avatarMaxDimension = 800;

  /// JPEG quality (0–100).
  static const int defaultQuality = 85;

  final ImageCropShape shape;

  /// Locked aspect ratio; both null = free crop.
  final double? aspectRatioX;
  final double? aspectRatioY;
  final int maxDimension;
  final int quality;

  bool get isAspectLocked => aspectRatioX != null && aspectRatioY != null;
}
