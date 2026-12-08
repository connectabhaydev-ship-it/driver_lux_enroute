import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import 'screens/driver_details_screen.dart';

/// Settings sub-screens, nested under the Settings tab. They open on the root
/// navigator so they cover the bottom nav.
@immutable
abstract final class SettingsRoutes {
  const SettingsRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: DriverDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const DriverDetailsScreen(),
      routes: [
        appRoute(
          path: DriverDetailsScreen.editPath,
          parentNavigatorKey: navigationService.navigatorStateKey,
          builder: (_, _) => const DriverDetailsScreen(editing: true),
        ),
      ],
    ),
  ];
}
