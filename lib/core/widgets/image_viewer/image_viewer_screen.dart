import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../app_bars/app_bars.dart';
import '../universal_image.dart';
import 'image_viewer_args.dart';

/// Full-screen photo on a dark background, below an app bar with only the back
/// button: pinch to zoom, drag to pan. Shown with [UniversalImage], so a
/// network photo comes from the disk cache.
class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({required this.args, super.key});

  final ImageViewerArgs args;

  static const String routeName = '/image-viewer';

  @override
  Widget build(BuildContext context) {
    // Light navigation bar icons over the dark background; the app bar sets the
    // status bar's.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light,
      child: Scaffold(
        key: CommonWidgetKeys.imageViewerPage,
        backgroundColor: context.colors.scrim,
        appBar: const AppAppBar(),
        body: SafeArea(
          child: InteractiveViewer(
            key: CommonWidgetKeys.imageViewerImage,
            maxScale: AppSizes.imageViewerMaxScale,
            child: Center(
              child: UniversalImage(
                path: args.path,
                sourceType: args.sourceType,
                fit: BoxFit.contain,
                semanticLabel: args.semanticLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
