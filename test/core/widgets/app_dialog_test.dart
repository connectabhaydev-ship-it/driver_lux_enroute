import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late NavigationService navigation;
  setUp(() => navigation = NavigationService());

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppLightTheme.theme,
      navigatorKey: navigation.navigatorStateKey,
      home: const Scaffold(),
    ),
  );

  Future<bool> open({String? cancelLabel}) =>
      AppDialogService(navigation).confirm(
        icon: const SizedBox(key: ValueKey<String>('icon')),
        title: 'Cancel Ride',
        message: 'Are you sure?',
        confirmLabel: 'Yes, Cancel',
        cancelLabel: cancelLabel,
      );

  testWidgets('shows title, message, icon, close and confirm', (tester) async {
    await pumpApp(tester);
    final result = open();
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.dialog), findsOneWidget);
    expect(find.text('Cancel Ride'), findsOneWidget);
    expect(find.text('Are you sure?'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('icon')), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.closeButton), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.dialogCancelButton), findsNothing);

    await tester.tap(find.byKey(CommonWidgetKeys.dialogConfirmButton));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
    expect(find.byKey(CommonWidgetKeys.dialog), findsNothing);
  });

  testWidgets('cancel is red, a postpone action (accent) yellow', (
    tester,
  ) async {
    final colors = AppLightTheme.theme.colorScheme;
    for (final (tone, color) in [
      (AppDialogTone.destructive, colors.error),
      (AppDialogTone.neutral, colors.error),
      (AppDialogTone.accent, colors.tertiary),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          home: AppDialog(
            title: 'Title',
            confirmLabel: 'Yes',
            cancelLabel: 'Later',
            tone: tone,
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Later')).style?.color,
        color,
        reason: '$tone',
      );
    }
  });

  testWidgets('cancel and close return false', (tester) async {
    await pumpApp(tester);
    var result = open(cancelLabel: 'Cancel');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.dialogCancelButton));
    await tester.pumpAndSettle();
    expect(await result, isFalse);

    result = open();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.closeButton));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  test('confirm returns false when no navigator is mounted', () async {
    expect(
      await AppDialogService(NavigationService()).confirm(
        icon: const SizedBox(),
        title: 't',
        message: 'm',
        confirmLabel: 'ok',
      ),
      isFalse,
    );
  });

  testWidgets('AppCircleButton presets: keys, size and screen-reader labels', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: Row(
            children: [
              AppCircleButton.close(onTap: () => taps++),
              AppCircleButton.back(onTap: () => taps++),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(CommonWidgetKeys.closeButton)).width,
      AppSizes.circleButton,
    );
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await tester.tap(find.byKey(CommonWidgetKeys.backButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
    semantics.dispose();
  });
}
