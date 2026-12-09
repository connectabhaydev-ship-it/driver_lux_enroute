import 'dart:ui' as ui;

import 'package:meta/meta.dart';

import '../services/logger_service/app_logger.dart';

@immutable
abstract final class ImageUtils {
  const ImageUtils._();

  /// The pixel size of the image file at [path], read from its header (the
  /// image isn't decoded); null when it can't be read.
  static Future<({int width, int height})?> sizeOf(String path) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(path);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final size = (width: descriptor.width, height: descriptor.height);
      descriptor.dispose();
      buffer.dispose();
      return size;
    } on Object catch (e) {
      AppLogger.debug('Image size unreadable: $e', tag: 'Image');
      return null;
    }
  }
}
