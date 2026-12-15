import 'package:material_ui/material_ui.dart';

/// Animation durations and curves — Material 3 motion tokens.
/// Aliases Flutter's [Durations] / [Easing] under intent-based names.
@immutable
abstract final class AppMotion {
  const AppMotion._();

  // ── Durations ──

  /// Micro-interactions: ripple, press scale, switch thumb.
  static const Duration instant = Durations.short2; // 100 ms

  /// Small components changing state: checkbox, icon swap, fade.
  static const Duration fast = Durations.short4; // 200 ms

  /// Default for most transitions: expand/collapse, cross-fade.
  static const Duration normal = Durations.medium2; // 300 ms

  /// Larger surfaces entering/leaving: bottom sheet, dialog, page.
  static const Duration slow = Durations.medium4; // 400 ms

  /// Full-screen / emphasized transitions.
  static const Duration slower = Durations.long2; // 500 ms

  /// Shimmer / skeleton loop.
  static const Duration shimmer = Durations.extralong4; // 1000 ms

  /// Debounce for search-as-you-type.
  static const Duration searchDebounce = Duration(milliseconds: 400);

  /// How long a toast stays on screen.
  static const Duration toastDuration = Duration(seconds: 3);

  /// How long `CountUpText` takes to count up to its value.
  static const Duration countUp = Durations.extralong2; // 900 ms

  /// Time per character of `TypewriterText`.
  static const Duration typewriterChar = Duration(milliseconds: 45);

  /// How long each text of `VerticalTextCycler` stays before the next slides in.
  static const Duration textCycleInterval = Duration(milliseconds: 2600);

  /// `VerticalTextCycler` slide distance, as a fraction of the text height.
  static const double textCycleSlide = 0.6;

  /// `VerticalTextCycler` swap: one symmetric curve for slide and fade.
  static const Curve textCycleCurve = Curves.easeInOutCubic;

  /// How long a carousel card stays before the next one slides in.
  static const Duration carouselInterval = Duration(seconds: 5);

  // ── Map markers (AppMap) ──

  /// A marker settling on a nearby point (a stopped car's last fix).
  static const Duration mapMarkerSettle = slow;

  /// Longest glide of a moving marker between two fixes (a bit over the
  /// driver's 4 s ride pace); longer gaps glide this long.
  static const Duration mapMarkerFollowMax = Duration(seconds: 5);

  /// A moving marker's next point after a gap this long (the app was in
  /// the background) settles ([mapMarkerSettle]) instead of a slow glide.
  static const Duration mapMarkerLongGap = Duration(seconds: 15);

  /// Time between glide frames: about 10 FPS, smooth for a car between
  /// 4–5 s fixes at a fraction of the map redraws of every vsync.
  static const Duration mapMarkerFrame = Duration(milliseconds: 100);

  /// How long a map the user moved away stays there, untouched, before it
  /// fits its content again.
  static const Duration mapAutoRefitDelay = Duration(seconds: 20);

  // ── Entrance & stagger (core/motion/EntranceAnimation) ──

  /// Entrance slide: start this fraction of the child's height below, then rise into place.
  static const Offset entranceSlide = Offset(0, 0.08);

  /// Delay between consecutive items in a staggered list.
  static const Duration staggerInterval = Duration(milliseconds: 50);

  /// Items after this many get no extra delay, so long lists never wait.
  static const int maxStaggeredItems = 8;

  /// Entrance delay for the item at [index] in a staggered list.
  static Duration stagger(int index) =>
      staggerInterval * (index < maxStaggeredItems ? index : maxStaggeredItems);

  // ── Curves ──

  /// Default for on-screen movement.
  static const Curve standard = Easing.standard;

  /// Elements entering the screen.
  static const Curve enter = Easing.emphasizedDecelerate;

  /// Elements leaving the screen.
  static const Curve exit = Easing.emphasizedAccelerate;

  /// A skeleton fading out over the loaded content.
  static const Curve skeletonFade = Curves.easeInOut;

  static const Curve standardDecelerate = Easing.standardDecelerate;
  static const Curve standardAccelerate = Easing.standardAccelerate;
}
