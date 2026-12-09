import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/navigation_service/focus_reset_observer.dart';
import '../../../core/services/navigation_service/router.dart';
import '../../earnings/presentation/screens/earnings_screen.dart';
import '../../history/presentation/screens/history_screen.dart';
import '../../rides/presentation/rides_routes.dart';
import '../../rides/presentation/screens/upcoming_rides_screen.dart';
import '../../settings/presentation/screens/settings_screen.dart';
import '../../settings/presentation/settings_routes.dart';
import 'screens/dashboard_shell.dart';

/// Signed-in tabs. `indexedStack` keeps every tab alive, so switching tabs
/// never rebuilds or refetches one (rules → "Tabs load once").
@immutable
abstract final class DashboardRoutes {
  const DashboardRoutes._();

  static final StatefulShellRoute shell = StatefulShellRoute.indexedStack(
    builder: (_, _, navigationShell) =>
        DashboardShell(navigationShell: navigationShell),
    branches: [
      _branch(
        UpcomingRidesScreen.routeName,
        const UpcomingRidesScreen(),
        routes: RidesRoutes.routes,
      ),
      _branch(EarningsScreen.routeName, const EarningsScreen()),
      _branch(HistoryScreen.routeName, const HistoryScreen()),
      _branch(
        SettingsScreen.routeName,
        const SettingsScreen(),
        routes: SettingsRoutes.routes,
      ),
    ],
  );

  static StatefulShellBranch _branch(
    String path,
    Widget screen, {
    List<RouteBase> routes = const [],
  }) => StatefulShellBranch(
    observers: [FocusResetObserver()],
    routes: [appRoute(path: path, builder: (_, _) => screen, routes: routes)],
  );
}
