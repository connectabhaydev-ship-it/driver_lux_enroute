import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The spinner never settles, so advance past the route transitions instead.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(AppMotion.slower);
}

void main() {
  testWidgets('AppLoadingOverlay blocks back and hides on demand', (
    tester,
  ) async {
    late VoidCallback hide;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => hide = AppLoadingOverlay.show(context),
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextButton));
    await settle(tester);
    expect(find.byKey(CommonWidgetKeys.loadingOverlay), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(CommonWidgetKeys.loadingOverlay), findsOneWidget);

    hide();
    hide(); // safe to call twice
    await settle(tester);
    expect(find.byKey(CommonWidgetKeys.loadingOverlay), findsNothing);
  });
}
