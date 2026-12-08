import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tones map to the palette', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          body: Column(
            children: [
              AppStatusLabel(text: 'Completed', tone: AppTone.success),
              AppStatusLabel(text: 'Cancelled', tone: AppTone.error),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Completed')).style?.color,
      AppColors.green,
    );
    expect(
      tester.widget<Text>(find.text('Cancelled')).style?.color,
      AppColors.red,
    );
  });
}
