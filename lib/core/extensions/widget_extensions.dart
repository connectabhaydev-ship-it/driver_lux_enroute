import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

extension SkeletonizeX on Widget {
  /// Shows a skeleton of this widget while [loading].
  /// Pass an [effect] once the design system defines skeleton colours;
  /// otherwise skeletonizer's theme-aware default is used.
  Widget skeletonize({
    bool loading = true,
    bool ignorePointers = true,
    bool ignoreContainers = true,
    PaintingEffect? effect,
  }) => Skeletonizer(
    enabled: loading,
    ignorePointers: ignorePointers,
    ignoreContainers: ignoreContainers,
    enableSwitchAnimation: true,
    justifyMultiLineText: false,
    effect: effect,
    child: Skeleton.shade(shade: loading, child: this),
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
