import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../services/logger_service/app_logger.dart';

@immutable
abstract final class UiUtils {
  const UiUtils._();

  /// Pre-loads SVG and raster assets so the first frame that shows them does not flicker.
  static Future<void> precacheAssets(
    BuildContext context,
    List<String> assetPaths,
  ) async {
    for (final path in assetPaths) {
      try {
        if (path.toLowerCase().endsWith('.svg')) {
          // loadBytes stores the result in flutter_svg's cache.
          await SvgAssetLoader(path).loadBytes(null);
        } else {
          if (!context.mounted) return;
          await precacheImage(AssetImage(path), context);
        }
      } on Object catch (e, s) {
        AppLogger.warning(
          'Failed to precache $path',
          tag: 'UiUtils',
          error: e,
          stackTrace: s,
        );
      }
    }
  }

  /// Hides the status and navigation bars.
  static Future<void> enterFullScreen() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  /// Restores the status and navigation bars.
  static Future<void> exitFullScreen() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  /// Runs [action] after the current frame (optionally after [delay]),
  /// e.g. to navigate or show a dialog from `initState`.
  static void runAfterFrame(
    VoidCallback action, {
    Duration delay = Duration.zero,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (delay == Duration.zero) {
        action();
      } else {
        Future<void>.delayed(delay, action);
      }
    });
  }
}
