import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/constants/constants.dart';
import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import 'args/ride_args.dart';
import 'screens/active_ride_screen.dart';
import 'screens/rate_rider_screen.dart';
import 'screens/ride_details_screen.dart';
import 'screens/ride_request_screen.dart';

/// Rides sub-screens, nested under the History tab. They open on the
/// root navigator so they cover the bottom nav; [RideArgs] is the `extra`.
@immutable
abstract final class RidesRoutes {
  const RidesRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: RideDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<RideArgs>(RoutePaths.upcomingRides),
      builder: (_, state) {
        final args = state.extra! as RideArgs;
        return RideDetailsScreen(
          ride: args.ride,
          onAnswer: args.onAnswer,
          onProgress: args.onProgress,
        );
      },
    ),
    appRoute(
      path: RideRequestScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<RideArgs>(RoutePaths.upcomingRides),
      builder: (_, state) {
        final args = state.extra! as RideArgs;
        return RideRequestScreen(
          ride: args.ride,
          onAnswer: args.onAnswer,
          onProgress: args.onProgress,
          hasOtherUnderway: args.hasOtherUnderway,
        );
      },
    ),
    appRoute(
      path: ActiveRideScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<RideArgs>(RoutePaths.upcomingRides),
      builder: (_, state) {
        final args = state.extra! as RideArgs;
        return ActiveRideScreen(
          ride: args.ride,
          onProgress: args.onProgress,
          onAnswer: args.onAnswer,
        );
      },
    ),
    appRoute(
      path: RateRiderScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: requireExtra<RideArgs>(RoutePaths.upcomingRides),
      builder: (_, state) =>
          RateRiderScreen(ride: (state.extra! as RideArgs).ride),
    ),
  ];
}
