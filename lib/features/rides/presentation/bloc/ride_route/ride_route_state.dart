part of 'ride_route_cubit.dart';

/// A ride's routes, each fetched once: the driver's way to the pickup and
/// pickup → drop-off, with how far the car has come on each.
@immutable
class RideRouteState extends Equatable {
  const RideRouteState({this.toPickup, this.toDropOff, this.leg});

  final RouteProgress? toPickup;
  final RouteProgress? toDropOff;

  /// The leg Active Ride shows; null: none (Ride Details, hourly after the
  /// pickup).
  final RouteLeg? leg;

  RouteProgress? of(RouteLeg leg) => switch (leg) {
    RouteLeg.toPickup => toPickup,
    RouteLeg.toDropOff => toDropOff,
  };

  /// The whole pickup → drop-off line (Ride Details).
  List<GeoPoint> get fullRoute => toDropOff?.points ?? const [];

  /// A finished ride's line (Ride Details): the cached route, else a
  /// straight one between the pins. A route that was fetched again on the
  /// way starts where the car was, so it is joined to the pickup.
  List<GeoPoint> finishedRoute(GeoPoint? pickup, GeoPoint? dropOff) {
    if (pickup == null || dropOff == null) return const [];
    final route = toDropOff;
    if (route == null || route.points.isEmpty) return [pickup, dropOff];
    return route.from == null ? [pickup, ...route.points] : route.points;
  }

  /// Pickup → drop-off's length and drive time, as the route API gave
  /// them ([DrivingRoute.none] until fetched): the fallback for a ride
  /// whose time or distance the API lacks ([Ride.tripEstimate]).
  DrivingRoute get rideEstimate => switch (toDropOff) {
    final route? => DrivingRoute(
      distanceMeters: route.distanceMeters,
      durationSeconds: route.durationSeconds,
    ),
    null => DrivingRoute.none,
  };

  /// What is still ahead on the shown leg (Active Ride).
  List<GeoPoint> get remaining => switch (leg) {
    final leg? => of(leg)?.remaining ?? const [],
    null => const [],
  };

  /// Active Ride's line, as its two stored parts: what is left of the
  /// shown leg and, while the driver drives to the pickup, the ride after
  /// it (pickup → drop-off; never fetched for hourly rides). Joined by
  /// [joined].
  (List<GeoPoint>, List<GeoPoint>) get ahead =>
      (remaining, leg == RouteLeg.toPickup ? fullRoute : const []);

  /// [ahead] as one line: driver → pickup → drop-off before the pickup.
  static List<GeoPoint> joined((List<GeoPoint>, List<GeoPoint>) ahead) =>
      ahead.$2.isEmpty ? ahead.$1 : [...ahead.$1, ...ahead.$2];

  /// [progress] as [leg]'s route.
  RideRouteState withLeg(RouteLeg leg, RouteProgress? progress) =>
      RideRouteState(
        toPickup: leg == RouteLeg.toPickup ? progress : toPickup,
        toDropOff: leg == RouteLeg.toDropOff ? progress : toDropOff,
        leg: this.leg,
      );

  /// Shows [leg] (null: none).
  RideRouteState showing(RouteLeg? leg) =>
      RideRouteState(toPickup: toPickup, toDropOff: toDropOff, leg: leg);

  @override
  List<Object?> get props => [toPickup, toDropOff, leg];
}
