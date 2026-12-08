import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_motion.dart';

/// Counts a number up from zero to [value] the first time it's built, then
/// animates from the current number to any new [value].
///
/// [format] turns each frame's number into text (e.g. a currency). Screen
/// readers always get the final text. With "reduce motion" on, the value
/// shows at once.
class CountUpText extends StatelessWidget {
  const CountUpText(this.value, {required this.format, this.style, super.key});

  final num value;
  final String Function(num value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: format(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: reduceMotion ? Duration.zero : AppMotion.countUp,
        curve: AppMotion.enter,
        // Whole values count in whole steps, so no decimals flicker in.
        builder: (context, current, _) => Text(
          format(value % 1 == 0 ? current.round() : current),
          style: style,
        ),
      ),
    );
  }
}
