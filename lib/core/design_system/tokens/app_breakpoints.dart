import 'package:flutter/widgets.dart';

/// Material 3 window size classes, by window width (dp).
enum WindowSizeClass {
  /// Phones in portrait (< 600).
  compact,

  /// Tablets in portrait, foldables (600–839).
  medium,

  /// Tablets in landscape (840–1199).
  expanded,

  /// Large tablets, desktop (1200–1599).
  large,

  /// Very large screens (≥ 1600).
  extraLarge;

  bool get isCompact => this == compact;
  bool get isAtLeastMedium => index >= medium.index;
  bool get isAtLeastExpanded => index >= expanded.index;
}

/// Width breakpoints for responsive layouts (Material 3 window size classes).
@immutable
abstract final class AppBreakpoints {
  const AppBreakpoints._();

  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;
  static const double extraLarge = 1600;

  static WindowSizeClass fromWidth(double width) {
    if (width >= extraLarge) return WindowSizeClass.extraLarge;
    if (width >= large) return WindowSizeClass.large;
    if (width >= expanded) return WindowSizeClass.expanded;
    if (width >= medium) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  /// Size class of the current window. Rebuilds only when the width changes.
  static WindowSizeClass of(BuildContext context) =>
      fromWidth(MediaQuery.widthOf(context));
}
