import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../domain/entities/ride.dart';
import 'screens/ride_details_screen.dart';
import 'screens/ride_request_screen.dart';
import 'screens/upcoming_rides_screen.dart';

/// Rides sub-screens, nested under the Upcoming Rides tab. They open on the
/// root navigator so they cover the bottom nav; the ride is the `extra`.
@immutable
abstract final class RidesRoutes {
  const RidesRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: RideDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<Ride>(UpcomingRidesScreen.routeName),
      builder: (_, state) => RideDetailsScreen(ride: state.extra! as Ride),
    ),
    appRoute(
      path: RideRequestScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<Ride>(UpcomingRidesScreen.routeName),
      builder: (_, state) => RideRequestScreen(ride: state.extra! as Ride),
    ),
  ];
}
