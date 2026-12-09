import 'package:flutter/foundation.dart';

import '../../domain/entities/ride.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';

/// Route `extra` for Ride Request and Ride Details.
@immutable
class RideArgs {
  const RideArgs({required this.ride, this.onAnswer});

  final Ride ride;

  /// Applies the driver's answer (accept / reject / cancel) to the screen
  /// that opened this one, so Upcoming Rides updates without a refetch. It
  /// travels with the ride when Ride Request is replaced by Ride Details.
  final ValueChanged<RideAssignmentState>? onAnswer;
}
