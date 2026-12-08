import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_motion.dart';

/// The one way to make a custom item tappable (cards, tiles, list rows,
/// images, containers): scales [child] down while pressed, then calls [onTap].
///
/// - Announced as a button to screen readers ([semanticLabel] optional).
/// - [tooltip] shows on long-press / hover; pass one for icon-only items.
/// - Plays the platform tap feedback (Android click / haptic), like Material buttons.
/// - `onTap: null` and no [onLongPress] = disabled: no animation, no semantics action.
///
/// Material buttons (`FilledButton`, `TextButton` …) already have press
/// feedback from the theme — don't wrap them.
class PressableContainer extends StatefulWidget {
  const PressableContainer({
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.pressedScale = defaultScale,
    this.semanticLabel,
    this.tooltip,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// [pressedScale] for a tappable item that must not shrink (tap feedback
  /// and semantics stay).
  static const double noScale = 1;

  /// Default [pressedScale]: a slight shrink while pressed.
  static const double defaultScale = 0.95;

  /// Scale while pressed ([noScale] = no shrink).
  final double pressedScale;

  /// Screen-reader label when [child] has no readable text (e.g. an icon or image).
  final String? semanticLabel;

  /// Tooltip on long-press / hover for icon-only items (back, close, nav
  /// tabs …). Not re-announced: screen readers read [semanticLabel], which
  /// defaults to this text.
  final String? tooltip;

  @override
  State<PressableContainer> createState() => _PressableContainerState();
}

class _PressableContainerState extends State<PressableContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.instant,
  );
  late final Animation<double> _scale =
      Tween<double>(begin: 1, end: widget.pressedScale).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOut,
          reverseCurve: Curves.easeOutBack,
        ),
      );

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  /// False once disposed, so a cancelled press never touches the controller.
  bool _alive = true;

  /// The route's cover animation: runs when another screen is pushed on top
  /// (or popped back off). Watched to drop an unfinished press.
  Animation<double>? _cover;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hidden under a screen this route's cover animation doesn't see (a tab
    // inside the shell covered by a root route): drop the press too, or the
    // muted ticker replays it on coming back.
    if (!TickerMode.valuesOf(context).enabled) _controller.value = 0;
    final cover = ModalRoute.of(context)?.secondaryAnimation;
    if (identical(cover, _cover)) return;
    _cover?.removeStatusListener(_onCoverStatus);
    _cover = cover?..addStatusListener(_onCoverStatus);
  }

  /// A screen opened on top of (or popped off) this one: abort the press at
  /// once instead of finishing it, so it never replays on coming back.
  /// `isCurrent` isn't used: a router (go_router) swaps pages during build,
  /// when the covered route doesn't notify its dependents.
  void _onCoverStatus(AnimationStatus status) {
    if (status.isAnimating) _controller.value = 0;
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) {
      unawaited(_controller.reverse());
      return;
    }
    unawaited(Feedback.forTap(context));
    // Keep the pressed state visible briefly even on a quick tap. Started
    // before onTap, so a screen it opens can still abort it.
    _controller.forward().whenCompleteOrCancel(() {
      if (_alive) unawaited(_controller.reverse());
    });
    widget.onTap!();
  }

  void _onLongPress() {
    unawaited(Feedback.forLongPress(context));
    widget.onLongPress!();
    unawaited(_controller.reverse());
  }

  @override
  void dispose() {
    _alive = false;
    _cover?.removeStatusListener(_onCoverStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressable = Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _controller.forward() : null,
        onTapUp: _enabled ? _onTapUp : null,
        onTapCancel: _enabled ? _controller.reverse : null,
        onLongPress: widget.onLongPress == null ? null : _onLongPress,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
    final tooltip = widget.tooltip;
    return tooltip == null
        ? pressable
        : Tooltip(
            message: tooltip,
            excludeFromSemantics: true,
            child: pressable,
          );
  }
}
