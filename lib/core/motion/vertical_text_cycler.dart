import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_motion.dart';

/// Shows [texts] (at least one) one at a time: every [interval] the current
/// text slides up and fades out while the next slides up from below and fades
/// in (e.g. rotating hints).
///
/// Uses the ambient [DefaultTextStyle] unless [style] is passed. Pauses when
/// its ticker is muted (an offstage tab) or [animate] is false; with "reduce motion" on it shows only
/// the first text. Screen readers read [semanticLabel] (default: the first
/// text) instead of the changing texts.
class VerticalTextCycler extends StatefulWidget {
  const VerticalTextCycler({
    required this.texts,
    this.style,
    this.interval = AppMotion.textCycleInterval,
    this.semanticLabel,
    this.animate = true,
    super.key,
  });

  final List<String> texts;
  final TextStyle? style;
  final Duration interval;
  final String? semanticLabel;

  /// False pauses the cycle (a running swap still finishes); true resumes it
  /// where it paused.
  final bool animate;

  @override
  State<VerticalTextCycler> createState() => _VerticalTextCyclerState();
}

class _VerticalTextCyclerState extends State<VerticalTextCycler>
    with TickerProviderStateMixin {
  /// Waits [VerticalTextCycler.interval] between swaps.
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: widget.interval,
  )..addStatusListener(_onWaitStatus);

  /// Drives one swap; starts at 1 so the first text is fully shown.
  late final AnimationController _swap = AnimationController(
    vsync: this,
    duration: AppMotion.slower,
    value: 1,
  )..addStatusListener(_onSwapStatus);

  late final CurvedAnimation _progress = CurvedAnimation(
    parent: _swap,
    curve: AppMotion.textCycleCurve,
  );

  // Built once: during a swap only these transitions repaint, nothing rebuilds.
  late final Animation<Offset> _inSlide = Tween(
    begin: const Offset(0, AppMotion.textCycleSlide),
    end: Offset.zero,
  ).animate(_progress);
  late final Animation<Offset> _outSlide = Tween(
    begin: Offset.zero,
    end: const Offset(0, -AppMotion.textCycleSlide),
  ).animate(_progress);
  late final Animation<double> _outOpacity = ReverseAnimation(_progress);

  /// Shown text index, and the one sliding out (null when no swap runs).
  final ValueNotifier<({int current, int? previous})> _shown = ValueNotifier((
    current: 0,
    previous: null,
  ));

  void _onWaitStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final current = _shown.value.current;
    _shown.value = (
      current: (current + 1) % widget.texts.length,
      previous: current,
    );
    _swap.forward(from: 0);
    _wait.forward(from: 0);
  }

  void _onSwapStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _shown.value = (current: _shown.value.current, previous: null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(VerticalTextCycler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _sync();
  }

  /// Starts, pauses or resets the cycle for the current settings.
  void _sync() {
    if (widget.texts.length < 2 || MediaQuery.disableAnimationsOf(context)) {
      _wait.stop();
      _swap.value = 1;
      _shown.value = (current: 0, previous: null);
    } else if (!widget.animate) {
      _wait.stop(canceled: false);
    } else if (!_wait.isAnimating) {
      // Resume where it paused; restart if it paused at its very end.
      _wait.forward(from: _wait.value >= 1 ? 0 : null);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _wait.dispose();
    _swap.dispose();
    _shown.dispose();
    super.dispose();
  }

  Widget _text(int index) => Text(
    widget.texts[index],
    style: widget.style,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? widget.texts.first,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: ClipRect(
          child: ValueListenableBuilder(
            valueListenable: _shown,
            builder: (context, shown, _) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                if (shown.previous case final previous?)
                  SlideTransition(
                    position: _outSlide,
                    child: FadeTransition(
                      opacity: _outOpacity,
                      child: _text(previous),
                    ),
                  ),
                SlideTransition(
                  position: _inSlide,
                  child: FadeTransition(
                    opacity: _progress,
                    child: _text(shown.current),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
