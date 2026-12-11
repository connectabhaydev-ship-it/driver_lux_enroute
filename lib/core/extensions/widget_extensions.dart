import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../motion/skeleton_switcher.dart';

extension SkeletonizeX on Widget {
  /// Shows a skeleton of this widget while [loading], then fades it out over
  /// the content ([SkeletonSwitcher], no flash).
  /// Pass an [effect] once the design system defines skeleton colours;
  /// otherwise skeletonizer's default for the app theme is used.
  Widget skeletonize({
    bool loading = true,
    bool ignorePointers = true,
    bool ignoreContainers = true,
    PaintingEffect? effect,
  }) => SkeletonSwitcher(
    loading: loading,
    skeleton: Skeletonizer(
      ignorePointers: ignorePointers,
      ignoreContainers: ignoreContainers,
      justifyMultiLineText: false,
      effect: effect,
      child: Skeleton.shade(child: this),
    ),
    child: this,
  );
}

extension PullToRefreshX on Widget {
  /// Wraps a scrollable in a [RefreshIndicator] (colours from the theme).
  Widget withPullToRefresh({required Future<void> Function() onRefresh}) =>
      RefreshIndicator(onRefresh: onRefresh, child: this);
}

extension PaddingX on Widget {
  /// Pads with a spacing token: `child.withPadding(AppSpacing.allMd)`.
  /// Takes [EdgeInsetsGeometry] (not raw numbers) so only tokens are used.
  Widget withPadding(EdgeInsetsGeometry padding) =>
      Padding(padding: padding, child: this);
}
