import 'package:meta/meta.dart';

import '../universal_image.dart';

/// What `ImageViewerScreen` shows: an image [path] of [sourceType] (a URL
/// keeps the disk cache of `UniversalImage`).
@immutable
final class ImageViewerArgs {
  const ImageViewerArgs({
    required this.path,
    this.sourceType = ImageSourceType.network,
    this.semanticLabel,
  });

  final String path;
  final ImageSourceType sourceType;

  /// What the image shows, for screen readers.
  final String? semanticLabel;
}
