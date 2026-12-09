import 'package:meta/meta.dart';

import 'ride.dart';

/// The answer to a ride update (accept / reject / cancel, or a status step):
/// the booking as the server now
/// holds it (null if it sent none) and its readable message (`''` when it
/// only says "Success").
@immutable
class RideAssignmentResult {
  const RideAssignmentResult({this.ride, this.message = ''});

  final Ride? ride;
  final String message;
}
