import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Dot + short status text (design: "Driver assigned", "Driver pending",
/// "Completed", "Cancelled").
class AppStatusLabel extends StatelessWidget {
  const AppStatusLabel({
    required this.text,
    required this.tone,
    this.style,
    super.key,
  });

  final String text;
  final AppTone tone;

  /// Text style before the tone colour; defaults to `labelMedium`
  /// (trip details uses a larger one).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = tone.color(context.colors);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.statusDot,
          height: AppSizes.statusDot,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        AppSpacing.hGapSm,
        Flexible(
          child: Text(
            text,
            style: (style ?? context.text.labelMedium)?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
