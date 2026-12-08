import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows each stop with yellow first and black last dot', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          body: RouteStops(
            stops: [
              RouteStop(caption: 'PICKUP', address: 'JFK Terminal 4'),
              RouteStop(caption: 'DROP-OFF', address: '24W, 24th Street'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('JFK Terminal 4'), findsOneWidget);
    expect(find.text('24W, 24th Street'), findsOneWidget);
    final dots = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RouteDot),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.shape == BoxShape.circle)
        .map((d) => d.color)
        .toList();
    expect(dots, [AppColors.yellow, AppColors.black]);
  });
}
