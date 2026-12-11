import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'title uses Heading 2, subtitle is gray Body at the theme line height',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          home: const Scaffold(
            body: AppScreenHeader(title: 'Welcome back', subtitle: 'Sign in'),
          ),
        ),
      );
      final title = tester.widget<Text>(find.text('Welcome back')).style;
      expect(title?.fontSize, 20);
      expect(title?.fontWeight, FontWeight.w600);
      final subtitle = tester.widget<Text>(find.text('Sign in')).style;
      expect(subtitle?.color, AppLightTheme.colorScheme.onSurfaceVariant);
      expect(subtitle?.fontSize, 14);
      expect(subtitle?.fontWeight, FontWeight.w400);
      expect(
        subtitle?.height,
        Theme.of(tester.element(find.text('Sign in')))
            .textTheme
            .bodyMedium
            ?.height,
      );
      expect(subtitle?.letterSpacing, 0);
    },
  );
}
