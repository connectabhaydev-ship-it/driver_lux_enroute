import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('counts down, then resend restarts the countdown', (
    tester,
  ) async {
    var resent = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ResendCodeTimer(
            wait: const Duration(seconds: 3),
            onResend: () => resent++,
          ),
        ),
      ),
    );
    expect(find.textContaining('00:03'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('00:02'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(CommonWidgetKeys.resendCodeButton), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.resendCodeButton));
    await tester.pump();
    expect(resent, 1);
    expect(find.textContaining('00:03'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // let the timer finish
  });
}
