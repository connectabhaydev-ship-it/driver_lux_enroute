import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/motion/motion.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Waits for the cycle timer, then (with slack for frame scheduling) for the
/// swap to end.
Future<void> _nextText(WidgetTester tester) async {
  await tester.pump(AppMotion.textCycleInterval);
  for (var i = 0; i < 3; i++) {
    await tester.pump(AppMotion.slower);
  }
}

/// The field fades its hint out (keeping its size) once there's text.
double _hintOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.text('One'),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    )
    .opacity;

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
  });
  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Future<void> pumpField(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: AnimatedHintField(
            controller: controller,
            focusNode: focusNode,
            hints: const ['One', 'Two'],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('hint line fits the Poppins glyphs, field stays 52', (
    tester,
  ) async {
    await pumpField(tester);
    // Poppins ascent + descent = 1.4 em; a shorter line is cropped.
    expect(
      tester.getSize(find.byType(VerticalTextCycler)).height,
      greaterThanOrEqualTo(AppTextStyles.input.fontSize! * 1.4),
    );
    expect(
      tester.getSize(find.byType(InputDecorator)).height,
      AppSizes.inputHeight,
    );
  });

  testWidgets('cycles while empty and unfocused', (tester) async {
    await pumpField(tester);
    expect(find.text('One'), findsOneWidget);
    await _nextText(tester);
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('One'), findsNothing);
  });

  testWidgets('focus pauses, typing hides, clear + unfocus resumes', (
    tester,
  ) async {
    await pumpField(tester);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await _nextText(tester);
    expect(find.text('One'), findsOneWidget, reason: 'paused on focus');

    await tester.enterText(find.byType(TextField), 'JFK');
    await tester.pump(AppMotion.slow);
    expect(_hintOpacity(tester), 0, reason: 'hidden while typing');

    controller.clear();
    focusNode.unfocus();
    await tester.pump(AppMotion.slow);
    expect(_hintOpacity(tester), 1, reason: 'shown again');
    await _nextText(tester);
    expect(find.text('Two'), findsOneWidget, reason: 'cycling again');
  });

  testWidgets('read-only: tap calls onTap and hints keep cycling', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: AnimatedHintField(
            readOnly: true,
            onTap: () => taps++,
            hints: const ['One', 'Two'],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(AnimatedHintField));
    await tester.pump(AppMotion.normal);
    expect(taps, 1);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isFalse,
      reason: 'a read-only field never takes focus',
    );
    await _nextText(tester);
    expect(find.text('Two'), findsOneWidget);
  });
}
