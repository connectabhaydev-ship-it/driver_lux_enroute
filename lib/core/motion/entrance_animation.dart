import 'dart:async';

import 'package:flutter/widgets.dart';

import '../design_system/tokens/app_motion.dart';
import 'skeleton_switcher.dart';

/// Fades [child] in while it rises slightly into place — the app's standard
/// entrance for screen content, cards and list items.
///
/// ```dart
/// EntranceAnimation(child: BookingSummary(...));
/// // Staggered list:
/// EntranceAnimation(delay: AppMotion.stagger(index), child: BookingCard(...));
/// ```
///
/// Uses only opacity and translation (GPU-cheap, no relayout) and plays once.
/// Inside a scrolled or scrolling list it shows [child] at once, so items
/// built by scrolling never fade in from blank. The same goes for content that
/// replaces its skeleton (`SkeletonSwitcher`, `skeletonize`).
/// With the system "reduce motion" setting on, [child] appears immediately.
class EntranceAnimation extends StatefulWidget {
  const EntranceAnimation({
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.normal,
    this.slide = AppMotion.entranceSlide,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Start offset as a fraction of the child's size ([Offset.zero] = fade only).
  final Offset slide;

  @override
  State<EntranceAnimation> createState() => _EntranceAnimationState();
}

class _EntranceAnimationState extends State<EntranceAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: widget.slide,
    end: Offset.zero,
  ).animate(_curve);
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context) ||
        SkeletonSwitcher.hasShownSkeleton(context) ||
        _builtByScroll()) {
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      _delay = Timer(widget.delay, () {
        if (mounted) unawaited(_controller.forward());
      });
    }
  }

  /// True when a lazy list builds this child because the user scrolled (the
  /// list is scrolling or already away from its start). Such items appear
  /// immediately, so a fast fling never shows blank, still-fading rows.
  bool _builtByScroll() {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || !position.hasPixels) return false;
    if (position.isScrollingNotifier.value) return true;
    // The first layout of a list builds its children before the extents
    // exist: that is the initial build, not a scroll.
    return position.hasContentDimensions &&
        position.pixels != position.minScrollExtent;
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(position: _offset, child: widget.child),
  );
}
