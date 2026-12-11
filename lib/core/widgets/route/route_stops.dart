import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../common_divider.dart';
import 'route_marks.dart';

/// One stop of [RouteStops].
@immutable
class RouteStop {
  const RouteStop({required this.caption, required this.address});

  /// Small gray caption ("PICKUP", "DROP-OFF") from l10n.
  final String caption;
  final String address;
}

/// Vertical route (design: trip cards, details, confirmation): the first stop
/// has a yellow dot, the others black, joined by a dashed yellow line.
class RouteStops extends StatelessWidget {
  const RouteStops({
    required this.stops,
    this.onDark = false,
    this.accentCaptions = false,
    this.divided = false,
    this.addressMaxLines,
    super.key,
  });

  final List<RouteStop> stops;

  /// White text / dots for the dark confirmation screen.
  final bool onDark;

  /// Yellow captions (design: trip history cards).
  final bool accentCaptions;

  /// A divider under every stop but the last (design: trip history cards).
  final bool divided;

  /// Cuts each address with an ellipsis after this many lines (trip cards).
  /// Null shows it in full.
  final int? addressMaxLines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, stop) in stops.indexed)
        _StopRow(
          stop: stop,
          isFirst: i == 0,
          isLast: i == stops.length - 1,
          onDark: onDark,
          accentCaption: accentCaptions,
          divided: divided,
          addressMaxLines: addressMaxLines,
        ),
    ],
  );
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.isFirst,
    required this.isLast,
    required this.onDark,
    required this.accentCaption,
    required this.divided,
    required this.addressMaxLines,
  });

  final RouteStop stop;
  final bool isFirst;
  final bool isLast;
  final bool onDark;
  final bool accentCaption;
  final bool divided;
  final int? addressMaxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textColor = onDark ? colors.onInverseSurface : colors.onSurface;
    final captionStyle = context.text.bodySmall?.copyWith(
      color: accentCaption
          ? colors.tertiary
          : (onDark ? colors.onInverseSurface : colors.onSurfaceVariant),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.iconMd,
            child: Column(
              children: [
                // Centred on the caption's first line at any text scale.
                SizedBox(
                  height: _lineHeight(context, stop.caption, captionStyle),
                  child: Center(
                    child: RouteDot(isPickup: isFirst, onDark: onDark),
                  ),
                ),
                if (!isLast) const Expanded(child: RouteDashedLine()),
              ],
            ),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                // Divided: the same gap below the divider as above it, so it sits
                // centred between the two stops.
                bottom: isLast
                    ? AppSpacing.none
                    : (divided ? AppSpacing.sm : AppSpacing.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stop.caption, style: captionStyle),
                  AppSpacing.vGapXxs,
                  Text(
                    stop.address,
                    maxLines: addressMaxLines,
                    overflow: addressMaxLines == null
                        ? null
                        : TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(color: textColor),
                  ),
                  if (divided && !isLast) ...[
                    AppSpacing.vGapSm,
                    const CommonDivider(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Height of one line of [style] as rendered here (text scale included).
  static double _lineHeight(
    BuildContext context,
    String text,
    TextStyle? style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }
}
