import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../design_system/tokens/app_motion.dart';
import '../design_system/tokens/app_opacity.dart';

/// Three dots that pulse in turn: a value that is still loading, drawn in
/// its own text [style] so it sits where the value will appear (e.g. the
/// Earnings total) without a skeleton over the whole card.
///
/// A loader, so it loops; with "reduce motion" on the dots stay still.
/// Screen readers hear [semanticLabel].
class LoadingDots extends StatefulWidget {
  const LoadingDots({required this.semanticLabel, this.style, super.key});

  final String semanticLabel;
  final TextStyle? style;

  static const int _count = 3;

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Dot [index]'s opacity at [t]: each dot peaks a third of a cycle after
  /// the one before it.
  double _opacity(int index, double t) {
    final phase = (t - index / LoadingDots._count) % 1;
    final wave = (math.sin(phase * 2 * math.pi) + 1) / 2;
    return AppOpacity.disabledContent +
        (AppOpacity.opaque - AppOpacity.disabledContent) * wave;
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.style?.color ?? DefaultTextStyle.of(context).style.color;
    return Semantics(
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Text.rich(
            TextSpan(
              children: [
                for (var i = 0; i < LoadingDots._count; i++)
                  TextSpan(
                    text: AppStrings.loadingDot,
                    style: TextStyle(
                      color: color?.withValues(
                        alpha: _opacity(i, _controller.value),
                      ),
                    ),
                  ),
              ],
            ),
            style: widget.style,
          ),
        ),
      ),
    );
  }
}
