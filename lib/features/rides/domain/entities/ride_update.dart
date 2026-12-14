import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'ride.dart';

/// A change to one of the driver's rides that came from a push.
@immutable
sealed class RideUpdate {
  const RideUpdate();

  /// The ride it is about.
  String get rideId;
}

/// The ride as the server now holds it (new offer, extended hours, new
/// destination).
final class RideChanged extends RideUpdate {
  const RideChanged(this.ride);

  final Ride ride;

  @override
  String get rideId => ride.id;
}

/// The ride is no longer the driver's ([reason]).
final class RideRemoved extends RideUpdate {
  const RideRemoved(this.rideId, this.reason, {this.message});

  @override
  final String rideId;
  final RideRemovalReason reason;

  /// The server's readable text for it (a 409's `data`); null → the
  /// [reason]'s own message.
  final String? message;
}
