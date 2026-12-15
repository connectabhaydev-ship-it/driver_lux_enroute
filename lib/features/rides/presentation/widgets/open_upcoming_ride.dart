import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/ride.dart';
import '../args/ride_args.dart';
import '../bloc/upcoming_rides/upcoming_rides_cubit.dart';
import '../screens/active_ride_screen.dart';
import '../screens/ongoing_rides_screen.dart';

/// Opens a ride of the [UpcomingRidesCubit] above this context.
extension OpenUpcomingRideX on BuildContext {
  /// Opens [routeName] for [ride]; the screen hands back the driver's answer
  /// and status steps, applied to the list without a refetch.
  void openUpcomingRide(String routeName, Ride ride) {
    push(routeName, extra: RideArgs.fromList(ride, read<UpcomingRidesCubit>()));
  }

  /// Opens Active Ride for the [ride] the driver just accepted. False (and
  /// nothing opens) when it can't move on or start yet, or while another
  /// ride is under way: Active Ride would take over that ride's shared
  /// location.
  bool openAcceptedRide(Ride? ride) {
    if (ride == null ||
        !ride.canGoToRide ||
        read<UpcomingRidesCubit>().state.hasOtherUnderway(ride.id)) {
      return false;
    }
    openUpcomingRide(ActiveRideScreen.routeName, ride);
    return true;
  }

  /// Opens Ongoing Rides over the current screen.
  void openOngoingRides() =>
      push(OngoingRidesScreen.routeName, extra: read<UpcomingRidesCubit>());

  /// Opens Active Ride for [ride] at once, then checks it with the server: a
  /// cached ride may have ended while the app was closed.
  void openUnderwayRide(Ride ride) {
    openUpcomingRide(ActiveRideScreen.routeName, ride);
    read<UpcomingRidesCubit>().recheck(ride.id);
  }
}
