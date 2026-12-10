import 'package:meta/meta.dart';

/// Live tracking thresholds shared by the customer and driver apps: route
/// matching (vanishing route), rerouting and GPS jitter.
@immutable
abstract final class TrackingConstants {
  const TrackingConstants._();

  /// A fix this close to the route (metres) is on it.
  static const double onRouteMeters = 50;

  /// How far ahead of the last matched point (metres along the route) a
  /// fix is matched first, so a loop passing near a later part of the
  /// route never cuts it. Over 4–5 s a car covers well under this.
  static const double matchAheadMeters = 300;

  /// This many off-route fixes in a row ask for a new route.
  static const int offRouteFixes = 3;

  /// Shortest gap between two reroutes of one trip.
  static const Duration rerouteCooldown = Duration(seconds: 60);

  /// Most reroutes per leg; after that the last route stays.
  static const int maxReroutesPerLeg = 5;

  /// A move shorter than this (metres) is GPS noise: the car stays put.
  static const double jitterMeters = 5;

  /// A jump longer than this (metres) snaps instead of gliding (e.g. the
  /// first fix after the app was in the background).
  static const double snapMeters = 500;
}
