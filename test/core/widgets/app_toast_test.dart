import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<List<bool>> _pump(WidgetTester tester, {String? title}) async {
  final dismissed = <bool>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppLightTheme.theme,
      home: Scaffold(
        body: AppToast(
          dismissibleKey: const ObjectKey(1),
          message: 'Saved',
          title: title,
          tone: AppTone.success,
          duration: AppMotion.toastDuration,
          onDismiss: dismissed.add,
        ),
      ),
    ),
  );
  return dismissed;
}

void main() {
  testWidgets('AppToast keys are wired', (tester) async {
    await _pump(tester, title: 'Done');
    for (final key in [
      CommonWidgetKeys.toast,
      CommonWidgetKeys.toastTitle,
      CommonWidgetKeys.toastMessage,
      CommonWidgetKeys.toastCloseButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('without a title the message is the title line', (tester) async {
    await _pump(tester);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.toastMessage), findsNothing);
  });

  testWidgets('✕ dismisses with the exit animation, once', (tester) async {
    final dismissed = await _pump(tester);
    await tester.tap(find.byKey(CommonWidgetKeys.toastCloseButton));
    await tester.pump(AppMotion.toastDuration);
    expect(dismissed, [true]);
  });

  testWidgets('closes itself when the countdown ends', (tester) async {
    final dismissed = await _pump(tester);
    await tester.pump(AppMotion.toastDuration);
    await tester.pump(AppMotion.instant);
    expect(dismissed, [true]);
  });

  testWidgets('holding pauses the countdown', (tester) async {
    final dismissed = await _pump(tester);
    final hold = await tester.startGesture(
      tester.getCenter(find.byKey(CommonWidgetKeys.toastTitle)),
    );
    await tester.pump(AppMotion.toastDuration * 2);
    expect(dismissed, isEmpty);
    await hold.up();
    await tester.pump(); // the countdown restarts on the next frame
    await tester.pump(AppMotion.toastDuration);
    await tester.pump(AppMotion.instant);
    expect(dismissed, [true]);
  });

  testWidgets('swiping away dismisses without the exit animation', (
    tester,
  ) async {
    final dismissed = await _pump(tester);
    await tester.fling(
      find.byKey(CommonWidgetKeys.toast),
      const Offset(600, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(dismissed, [false]);
  });
}
