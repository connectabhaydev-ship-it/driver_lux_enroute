import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// A read-only "label · value" line: grey label on the start, the value
/// on the end (Ride Summary trip details). The value uses all the space the
/// label leaves free and wraps only when that is full.
class AppDetailRow extends StatelessWidget {
  const AppDetailRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    super.key,
  });

  final String label;
  final String value;

  /// Larger value, for the one amount that matters most (ride offer earning).
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final labelStyle = text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: emphasized
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          AppSpacing.hGapMd,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _valueMaxWidth(
                context,
                constraints.maxWidth,
                labelStyle,
              ),
            ),
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: emphasized ? text.headlineSmall : text.labelLarge,
            ),
          ),
        ],
      ),
    );
  }

  /// The space left beside the label on one line, but never less than the
  /// minimum share, so a long label can't squeeze the value out.
  double _valueMaxWidth(
    BuildContext context,
    double rowWidth,
    TextStyle? labelStyle,
  ) => math.max(
    rowWidth - _lineWidth(context, label, labelStyle) - AppSpacing.md,
    rowWidth * AppSizes.detailRowValueMinFraction,
  );

  /// The width [value] takes on one line, styled the way [Text] styles it
  /// (default style, text scaling, the system's bold text).
  static double _lineWidth(
    BuildContext context,
    String value,
    TextStyle? style,
  ) {
    var effective = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.copyWith(fontWeight: FontWeight.bold);
    }
    final painter = TextPainter(
      text: TextSpan(text: value, style: effective),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }
}
