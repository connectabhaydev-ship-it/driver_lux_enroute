import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_env_values.dart';

void main() {
  setUpAll(() {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
  });

  testWidgets('SplashWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.byKey(SplashWidgetKeys.page), findsOneWidget);
    expect(find.byKey(SplashWidgetKeys.appNameText), findsOneWidget);
  });
}
