import 'package:driver_lux_enroute/app/flavor_banner.dart';
import 'package:driver_lux_enroute/config/env/app_environment.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, AppEnvironment environment) =>
    tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false, // as in App
        theme: AppLightTheme.theme,
        home: FlavorBanner(environment: environment, child: const Text('Home')),
      ),
    );

void main() {
  testWidgets('development shows a yellow DEV banner, bottom-right', (
    tester,
  ) async {
    await _pump(tester, AppEnvironment.development);
    final banner = tester.widget<Banner>(
      find.byKey(CommonWidgetKeys.flavorBanner),
    );
    expect(banner.message, 'DEV');
    expect(banner.color, AppColors.warning);
    expect(banner.location, BannerLocation.bottomEnd);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('staging shows a yellow STAGING banner', (tester) async {
    await _pump(tester, AppEnvironment.staging);
    final banner = tester.widget<Banner>(
      find.byKey(CommonWidgetKeys.flavorBanner),
    );
    expect(banner.message, 'STAGING');
    expect(banner.color, AppColors.warning);
  });

  testWidgets('production shows no banner', (tester) async {
    await _pump(tester, AppEnvironment.production);
    expect(find.byKey(CommonWidgetKeys.flavorBanner), findsNothing);
    expect(find.byType(Banner), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });
}
