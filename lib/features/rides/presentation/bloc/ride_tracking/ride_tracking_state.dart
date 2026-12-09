part of 'ride_tracking_cubit.dart';

@immutable
class RideTrackingState extends Equatable {
  const RideTrackingState({this.position, this.trail = const []});

  /// The driver's last known position; null until one is read.
  final GeoPoint? position;

  /// Points recorded while the trip is on, oldest first.
  final List<GeoPoint> trail;

  @override
  List<Object?> get props => [position, trail];
}
