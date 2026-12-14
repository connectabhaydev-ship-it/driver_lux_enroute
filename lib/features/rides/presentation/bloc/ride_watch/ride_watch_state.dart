part of 'ride_watch_cubit.dart';

@immutable
class RideWatchState extends Equatable {
  const RideWatchState({required this.ride, this.removed});

  /// The ride as last known.
  final Ride ride;

  /// Set once the ride is no longer the driver's: the screen closes.
  final RideRemoved? removed;

  @override
  List<Object?> get props => [ride, removed];
}
