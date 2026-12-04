import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Opens the dialog, taps [key] and returns what the dialog returned.
  Future<bool> tapIn(WidgetTester tester, Key key) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        navigatorKey: navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    );
    final result = UpdateAvailableDialog.show(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.updateAvailableDialog), findsOneWidget);
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.updateAvailableDialog), findsNothing);
    return result;
  }

  testWidgets('Update Now returns true', (tester) async {
    expect(
      await tapIn(tester, CommonWidgetKeys.updateAvailableUpdateNowButton),
      isTrue,
    );
  });

  testWidgets('Update Later returns false', (tester) async {
    expect(
      await tapIn(tester, CommonWidgetKeys.updateAvailableUpdateLaterButton),
      isFalse,
    );
  });

  testWidgets('close returns false', (tester) async {
    expect(await tapIn(tester, CommonWidgetKeys.closeButton), isFalse);
  });
}
