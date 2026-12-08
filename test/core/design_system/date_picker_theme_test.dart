import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selected day is a black rounded square with white text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: CalendarDatePicker(
            initialDate: DateTime(2025, 7, 20),
            firstDate: DateTime(2025),
            lastDate: DateTime(2026),
            onDateChanged: (_) {},
          ),
        ),
      ),
    );
    final theme = AppLightTheme.theme.datePickerTheme;
    expect(
      theme.dayBackgroundColor?.resolve({WidgetState.selected}),
      AppColors.black,
    );
    expect(
      theme.dayForegroundColor?.resolve({WidgetState.selected}),
      AppColors.white,
    );
    expect(find.text('20'), findsOneWidget);
  });
}
