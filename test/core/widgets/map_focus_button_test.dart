import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MapFocusButton carries its key, tooltip and calls back', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: MapFocusButton(onTap: () => taps++)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.mapFocusButton), findsOneWidget);
    // Not find.byTooltip: it matches the SDK's Tooltip, not material_ui's.
    expect(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == 'My location'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('MapFocusButton.recenter keeps the key, has its own label', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: MapFocusButton.recenter(onTap: () => taps++)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Re-center map'), findsOneWidget);
    await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
