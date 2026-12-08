import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selected is black; tapping reports the value', (tester) async {
    String? changed;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: AppSegmentedControl<String>(
            segments: const [
              AppSegment(value: 'up', label: 'Upcoming', id: 'upcoming'),
              AppSegment(value: 'past', label: 'Past', id: 'past'),
            ],
            selected: 'up',
            onChanged: (v) => changed = v,
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Upcoming')).style?.color,
      AppColors.white,
    );
    expect(
      tester.widget<Text>(find.text('Past')).style?.color,
      AppColors.black,
    );
    await tester.tap(find.byKey(CommonWidgetKeys.segment('past')));
    await tester.pumpAndSettle();
    expect(changed, 'past');
  });
}
