import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';

/// Loader size, from [AppSizes] progress-indicator tokens.
enum AppLoadingSize {
  /// 16 dp: inline next to text.
  small(AppSizes.progressIndicatorSm, AppSizes.borderThick),

  /// 24 dp: inside buttons and list rows.
  medium(AppSizes.progressIndicatorMd, AppSizes.borderThick),

  /// 48 dp: a whole screen or section loading.
  large(AppSizes.progressIndicatorLg, AppSizes.borderThick),

  /// 88 dp ring around a logo: the blocking loading overlay.
  extraLarge(AppSizes.progressIndicatorXl, AppSizes.progressStrokeXl);

  const AppLoadingSize(this.dimension, this.strokeWidth);

  final double dimension;
  final double strokeWidth;
}

/// The app's only loading indicator. Never use `CircularProgressIndicator`,
/// `LinearProgressIndicator` or `CupertinoActivityIndicator` directly
/// (enforced by `test/architecture/single_loader_test.dart`).
///
/// ```dart
/// const AppLoadingIndicator()                          // medium, primary colour
/// AppLoadingIndicator(color: colors.onPrimary)        // on a dark button
/// const AppLoadingIndicator.page()                     // centred, large: full screen / section
/// ```
/// For content placeholders use `skeletonize()` instead of a spinner.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    this.size = AppLoadingSize.medium,
    this.color,
    this.trackColor,
    super.key,
  }) : _centered = false;

  /// Large and centred in the available space.
  const AppLoadingIndicator.page({this.color, this.trackColor, super.key})
    : size = AppLoadingSize.large,
      _centered = true;

  final AppLoadingSize size;

  /// Defaults to the theme's primary colour.
  final Color? color;

  /// Faint full circle behind the arc; none by default.
  final Color? trackColor;
  final bool _centered;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox.square(
      dimension: size.dimension,
      child: CircularProgressIndicator(
        strokeWidth: size.strokeWidth,
        strokeCap: StrokeCap.round,
        color: color ?? Theme.of(context).colorScheme.primary,
        backgroundColor: trackColor,
      ),
    );
    return _centered ? Center(child: indicator) : indicator;
  }
}
