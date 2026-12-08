import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'AppTextLink is yellow and tappable; AppRichTextLink taps its link',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          home: Scaffold(
            body: Column(
              children: [
                AppTextLink(text: 'Forgot', onTap: () => taps++),
                AppRichTextLink(
                  text: 'No account?',
                  linkText: 'Sign Up',
                  onTap: () => taps++,
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Forgot')).style?.color,
        AppColors.yellow,
      );
      await tester.tap(find.text('Forgot'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(taps, 2);
      expect(
        tester.widget<Text>(find.text('Sign Up')).style?.decoration,
        TextDecoration.underline,
      );
    },
  );
}
