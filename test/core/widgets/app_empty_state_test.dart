import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows image, title, message and action', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          body: AppEmptyState(
            image: SizedBox(key: ValueKey<String>('img')),
            title: 'No rides',
            message: 'Plan your next trip',
            action: SizedBox(key: ValueKey<String>('action')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('img')), findsOneWidget);
    expect(find.text('No rides'), findsOneWidget);
    expect(find.text('Plan your next trip'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action')), findsOneWidget);
  });
}
