import 'package:driver_lux_enroute/core/design_system/tokens/app_motion.dart';
import 'package:driver_lux_enroute/core/motion/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(EntranceAnimation),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('EntranceAnimation fades in after its delay', (tester) async {
    await tester.pumpWidget(
      _app(
        EntranceAnimation(
          delay: AppMotion.stagger(2),
          child: const Text('Card'),
        ),
      ),
    );
    expect(_opacity(tester), 0);

    await tester.pump(AppMotion.stagger(2));
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('EntranceAnimation shows immediately with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const EntranceAnimation(child: Text('Card')), reduceMotion: true),
    );
    expect(_opacity(tester), 1);
  });

  test('stagger delay is capped for long lists', () {
    expect(AppMotion.stagger(0), Duration.zero);
    expect(
      AppMotion.stagger(100),
      AppMotion.stagger(AppMotion.maxStaggeredItems),
    );
  });

  testWidgets('AppAnimatedSwitcher switches instantly with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AppAnimatedSwitcher(child: Text('Loading', key: ValueKey('a'))),
        reduceMotion: true,
      ),
    );
    await tester.pumpWidget(
      _app(
        const AppAnimatedSwitcher(child: Text('Done', key: ValueKey('b'))),
        reduceMotion: true,
      ),
    );
    await tester.pump();
    expect(find.text('Loading'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });
}
