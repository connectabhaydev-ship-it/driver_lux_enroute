import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/motion/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

String _visibleText(WidgetTester tester) {
  final rich = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
  return (rich.children!.first as TextSpan).text!;
}

/// Waits for the cycle timer, then (with slack for frame scheduling) for the
/// slide to end and the outgoing text to be removed.
Future<void> _nextText(WidgetTester tester) async {
  await tester.pump(AppMotion.textCycleInterval);
  for (var i = 0; i < 3; i++) {
    await tester.pump(AppMotion.slow);
  }
}

void main() {
  testWidgets('TypewriterText types the text in once', (tester) async {
    await tester.pumpWidget(_app(const TypewriterText('Hello')));
    expect(_visibleText(tester), isEmpty);

    await tester.pump(AppMotion.typewriterChar * 2);
    expect(_visibleText(tester), 'He');

    await tester.pumpAndSettle();
    expect(_visibleText(tester), 'Hello');

    // A rebuild with new text shows it fully, without replaying.
    await tester.pumpWidget(_app(const TypewriterText('Hi there')));
    expect(_visibleText(tester), 'Hi there');
  });

  testWidgets('VerticalTextCycler slides to the next text and wraps', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const VerticalTextCycler(texts: ['One', 'Two'])),
    );
    await tester.pump(); // the cycle timer starts on the first frame
    expect(find.text('One'), findsOneWidget);

    await _nextText(tester);
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('One'), findsNothing);

    await _nextText(tester);
    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('VerticalTextCycler stays on the first text with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _app(const VerticalTextCycler(texts: ['One', 'Two'])),
      ),
    );
    await tester.pump(AppMotion.textCycleInterval * 2);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsNothing);
  });
}
