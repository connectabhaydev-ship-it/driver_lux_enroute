part of 'ride_route_cubit.dart';

@immutable
class RideRouteState extends Equatable {
  const RideRouteState({this.points = const [], this.from, this.to});

  /// The line to draw; empty until fetched.
  final List<GeoPoint> points;

  /// The pickup and drop-off [points] were fetched for.
  final GeoPoint? from;
  final GeoPoint? to;

  /// Whether [points] run from [pickup] to [dropOff]. A route cached before
  /// its ends were stored (null) is kept.
  bool connects(GeoPoint pickup, GeoPoint dropOff) =>
      (from == null && to == null) || (from == pickup && to == dropOff);

  @override
  List<Object?> get props => [points, from, to];
}
