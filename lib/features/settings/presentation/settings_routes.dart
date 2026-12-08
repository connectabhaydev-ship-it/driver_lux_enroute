import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../../auth/presentation/args/vehicle_details_args.dart';
import '../../auth/presentation/screens/vehicle_details_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/driver_details_screen.dart';
import 'screens/settings_screen.dart';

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
    appRoute(
      path: ChangePasswordScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const ChangePasswordScreen(),
    ),
    appRoute(
      path: VehicleDetailsScreen.settingsPath,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<VehicleDetailsArgs>(SettingsScreen.routeName),
      builder: (_, state) =>
          VehicleDetailsScreen(args: state.extra! as VehicleDetailsArgs),
    ),
  ];
}
