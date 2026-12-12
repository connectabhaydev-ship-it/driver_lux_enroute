import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../services/logger_service/app_logger.dart';

@immutable
abstract final class UiUtils {
  const UiUtils._();

  /// Pre-loads SVG and raster assets so the first frame that shows them does
  /// not pop in. Needs no `BuildContext`, so it runs from `bootstrap` before
  /// `runApp`; never throws (failures are logged).
  static Future<void> precacheAssets(List<String> assetPaths) async {
    final config = _imageConfiguration();
    await Future.wait(
      assetPaths.map((path) async {
        try {
          if (path.toLowerCase().endsWith('.svg')) {
            // loadBytes stores the result in flutter_svg's cache.
            await SvgAssetLoader(path).loadBytes(null);
          } else {
            await _precacheImage(AssetImage(path), config);
          }
        } on Object catch (e, s) {
          _logPrecacheFailure(path, e, s);
        }
      }),
    );
  }

  /// Warms a network photo (disk cache, then memory) before a screen shows
  /// it, e.g. the driver's photo in the Settings header: the same provider
  /// `UniversalImage` uses, so the screen hits the memory cache instead of
  /// showing a placeholder. Never throws (failures are logged).
  static Future<void> precacheNetworkImage(String? url) async {
    if (url == null || url.isEmpty) return;
    await _precacheImage(
      CachedNetworkImageProvider(url),
      _imageConfiguration(),
    );
  }

  /// What `createLocalImageConfiguration` gives a widget, from the platform
  /// view: same bundle (root) and pixel ratio, so the widget hits the cache.
  static ImageConfiguration _imageConfiguration() {
    final dispatcher = PlatformDispatcher.instance;
    return ImageConfiguration(
      bundle: rootBundle,
      devicePixelRatio: dispatcher.implicitView?.devicePixelRatio,
      locale: dispatcher.locale,
      platform: defaultTargetPlatform,
    );
  }

  /// Flutter's `precacheImage` without a `BuildContext`.
  static Future<void> _precacheImage(
    ImageProvider provider,
    ImageConfiguration config,
  ) {
    final completer = Completer<void>();
    final stream = provider.resolve(config);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (image, _) {
        if (!completer.isCompleted) completer.complete();
        // Keep the stream alive until the end of the frame so the cache
        // holds the image (see ImageCache._liveImages).
        SchedulerBinding.instance.addPostFrameCallback((_) {
          image.dispose();
          stream.removeListener(listener);
        }, debugLabel: 'UiUtils.precacheImage');
      },
      onError: (e, s) {
        if (!completer.isCompleted) completer.complete();
        stream.removeListener(listener);
        _logPrecacheFailure(provider, e, s);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  static void _logPrecacheFailure(Object asset, Object e, StackTrace? s) =>
      AppLogger.warning(
        'Failed to precache $asset',
        tag: 'UiUtils',
        error: e,
        stackTrace: s,
      );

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
