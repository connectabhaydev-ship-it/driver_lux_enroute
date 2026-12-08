import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selected is yellow; tap calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: Row(
            children: [
              AppChip(label: '11:00 am', selected: true, onTap: () => taps++),
              AppChip(label: '11:30 am', selected: false, onTap: () => taps++),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final decorations = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => (c.decoration! as BoxDecoration).color)
        .toList();
    expect(decorations, [AppColors.yellow, AppColors.white]);
    await tester.tap(find.text('11:30 am'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
