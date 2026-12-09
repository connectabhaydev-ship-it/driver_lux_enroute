import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/dashboard/presentation/dashboard_routes.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/upcoming_rides_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_notification_service.dart';

void main() {
  setUp(() async {
    await setUpAuthScreens();
    // Settings sub-routes open on the app's root navigator.
    getIt
      ..registerLazySingleton<BaseNavigationService>(NavigationService.new)
      // The dashboard asks for location, then notification permission.
      ..registerLazySingleton<BaseLocationService>(FakeLocationService.new)
      ..registerLazySingleton<BaseNotificationService>(
        FakeNotificationService.new,
      );
  });
  tearDown(getIt.reset);

  Widget app() => MaterialApp.router(
    theme: AppLightTheme.theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      navigatorKey: navigationService.navigatorStateKey,
      initialLocation: UpcomingRidesScreen.routeName,
      routes: [DashboardRoutes.shell],
    ),
  );

  testWidgets('DashboardWidgetKeys are wired; tabs switch and stay alive', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byKey(DashboardWidgetKeys.page), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.page), findsOneWidget);

    final tabs = {
      'earnings': EarningsWidgetKeys.page,
      'history': HistoryWidgetKeys.page,
      'settings': SettingsWidgetKeys.page,
    };
    for (final MapEntry(key: id, value: page) in tabs.entries) {
      await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab(id)));
      await tester.pumpAndSettle();
      expect(find.byKey(page), findsOneWidget);
    }

    // Rides is kept alive offstage by the indexed stack.
    expect(
      find.byKey(RidesWidgetKeys.page, skipOffstage: false),
      findsOneWidget,
    );
  });
}
