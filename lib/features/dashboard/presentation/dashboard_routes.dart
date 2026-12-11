import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/navigation_service/focus_reset_observer.dart';
import '../../../core/services/navigation_service/router.dart';
import '../../earnings/presentation/screens/earnings_screen.dart';
import '../../history/presentation/screens/history_screen.dart';
import '../../rides/presentation/rides_routes.dart';
import '../../rides/presentation/widgets/ride_offer_gate.dart';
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
        RideOfferGate(child: DashboardShell(navigationShell: navigationShell)),
    branches: [
      _branch(
        HistoryScreen.routeName,
        (state) => HistoryScreen(tab: HistoryScreen.tabOf(state.uri)),
        routes: RidesRoutes.routes,
      ),
      _branch(EarningsScreen.routeName, (_) => const EarningsScreen()),
      _branch(
        SettingsScreen.routeName,
        (_) => const SettingsScreen(),
        routes: SettingsRoutes.routes,
      ),
    ],
  );

  static StatefulShellBranch _branch(
    String path,
    Widget Function(GoRouterState state) screen, {
    List<RouteBase> routes = const [],
  }) => StatefulShellBranch(
    observers: [FocusResetObserver()],
    routes: [
      appRoute(
        path: path,
        builder: (_, state) => screen(state),
        routes: routes,
      ),
    ],
  );
}
