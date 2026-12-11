import 'package:flutter/foundation.dart';

import '../../domain/entities/ride.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../bloc/ride_list/ride_list_cubit.dart';

/// Route `extra` for Ride Request, Ride Details, Active Ride and Rate Rider.
@immutable
class RideArgs {
  const RideArgs({
    required this.ride,
    this.onAnswer,
    this.onProgress,
    this.hasOtherUnderway,
  });

  /// [ride] opened from a ride list ([list]): the driver's answers and
  /// status steps are applied to that list without a refetch.
  RideArgs.fromList(Ride ride, RideListCubit list)
    : this(
        ride: ride,
        onAnswer: list.applyAnswer,
        onProgress: list.applyProgress,
        hasOtherUnderway: () => list.state.hasOtherUnderway(ride.id),
      );

  final Ride ride;

  /// Applies the driver's answer (accept / reject / cancel) to the screen
  /// that opened this one, so Upcoming Rides updates without a refetch. It
  /// travels with the ride when Ride Request is replaced by another screen.
  final ValueChanged<RideAssignmentState>? onAnswer;

  /// Applies a status step on Active Ride (the ride on its new status) to
  /// the screen that opened it, so Upcoming Rides updates without a refetch.
  final ValueChanged<Ride>? onProgress;

  /// Whether another ride is under way now: accepting [ride] then doesn't
  /// open Active Ride over it.
  final ValueGetter<bool>? hasOtherUnderway;
}
