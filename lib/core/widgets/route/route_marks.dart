import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Stop dot of a route: yellow for the pickup, black (white on dark) for
/// the drop-off. Used by [RouteStops] and the location fields.
class RouteDot extends StatelessWidget {
  const RouteDot({required this.isPickup, this.onDark = false, super.key});

  final bool isPickup;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: AppSizes.routeDot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPickup
              ? colors.tertiary
              : (onDark ? colors.onInverseSurface : colors.primary),
        ),
      ),
    );
  }
}

/// Vertical dashed yellow connector between [RouteDot]s; fills its height.
class RouteDashedLine extends StatelessWidget {
  const RouteDashedLine({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.fromWidth(AppSizes.routeLine),
    painter: _DashedLinePainter(context.colors.tertiary),
  );
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = AppSizes.routeLine;
    final x = size.width / 2;
    for (
      var y = 0.0;
      y < size.height;
      y += AppSizes.routeDash + AppSizes.routeDashGap
    ) {
      final end = (y + AppSizes.routeDash).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, end), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
