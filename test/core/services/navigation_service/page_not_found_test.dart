import 'dart:async';

import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/services/navigation_service/route_logger.dart';
import 'package:driver_lux_enroute/core/services/navigation_service/router.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<GoRouter> pump(WidgetTester tester, {required bool signedIn}) async {
    final router = RouteLogger.attach(
      GoRouter(
        initialLocation: '/splash',
        redirect: (_, state) => sessionRedirect(state, signedIn: signedIn),
        errorBuilder: (_, _) => pageNotFound(signedIn: signedIn),
        routes: [
          for (final path in ['/splash', '/history', '/login'])
            GoRoute(path: path, builder: (_, _) => Text(path)),
        ],
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  for (final (signedIn, home, label) in [
    (true, '/history', 'Back to Home'),
    (false, '/login', 'Back to login'),
  ]) {
    testWidgets('CommonWidgetKeys are wired: Page not found, back to $home', (
      tester,
    ) async {
      final router = await pump(tester, signedIn: signedIn);
      router.go('/missing?id=1');
      await tester.pumpAndSettle();
      expect(find.byKey(CommonWidgetKeys.pageNotFoundPage), findsOneWidget);
      expect(find.text(label), findsOneWidget);

      await tester.tap(find.byKey(CommonWidgetKeys.pageNotFoundBackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(CommonWidgetKeys.pageNotFoundPage), findsNothing);
      expect(find.text(home), findsOneWidget);
    });
  }

  testWidgets('a pushed unknown page goes back to the previous screen', (
    tester,
  ) async {
    final router = await pump(tester, signedIn: true);
    unawaited(router.push('/missing'));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.pageNotFoundPage), findsOneWidget);
    expect(find.text('Go Back'), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.pageNotFoundBackButton));
    await tester.pumpAndSettle();
    expect(find.text('/history'), findsOneWidget);
  });

  testWidgets('system back leaves a page with no previous screen', (
    tester,
  ) async {
    final router = await pump(tester, signedIn: true);
    router.go('/missing');
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('/history'), findsOneWidget);
  });

  testWidgets('system back pops a pushed unknown page', (tester) async {
    final router = await pump(tester, signedIn: true);
    unawaited(router.push('/missing'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.pageNotFoundPage), findsNothing);
    expect(find.text('/history'), findsOneWidget);
  });
}
