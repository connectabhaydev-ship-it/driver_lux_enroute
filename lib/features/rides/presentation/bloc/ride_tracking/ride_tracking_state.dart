part of 'ride_tracking_cubit.dart';

@immutable
class RideTrackingState extends Equatable {
  const RideTrackingState({this.fix, this.trail = const []});

  /// The driver's last accepted fix (point, heading, speed); null until one
  /// is read.
  final LocationFix? fix;

  /// Points recorded while the trip is on, oldest first.
  final List<GeoPoint> trail;

  /// The driver's last known position; null until one is read.
  GeoPoint? get position => fix?.point;

  @override
  List<Object?> get props => [fix, trail];
}
