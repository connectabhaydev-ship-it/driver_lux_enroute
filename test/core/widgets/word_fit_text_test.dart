import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a word wider than the space shrinks instead of breaking', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Center(
            child: SizedBox(
              width: 60,
              child: Builder(
                builder: (context) => WordFitText(
                  'wrangler',
                  style: Theme.of(context).textTheme.headlineSmall,
                  maxLines: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('wrangler'));
    final size = tester.getSize(find.text('wrangler'));
    // One line: the height of a single line of the shrunk style.
    final style = text.style!;
    final lineHeight = (style.fontSize! * (style.height ?? 1.2)) * 1.3;
    expect(size.height, lessThan(lineHeight * 1.5));
  });
}
