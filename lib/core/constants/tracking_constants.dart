import 'package:meta/meta.dart';

/// Live tracking thresholds: route matching (vanishing route),
/// retries of a failed route call and GPS jitter.
@immutable
abstract final class TrackingConstants {
  const TrackingConstants._();

  /// A fix this close to the route (metres) is on it.
  static const double onRouteMeters = 50;

  /// How far ahead of the last matched point (metres along the route) a
  /// fix is matched first, so a loop passing near a later part of the
  /// route never cuts it. Over 4–5 s a car covers well under this.
  static const double matchAheadMeters = 300;

  /// A driver this close to the pickup (metres) has reached it, whichever
  /// way they came: the line to the pickup is removed. Wider than
  /// [onRouteMeters], as a pin can be off the road the line ends on.
  static const double reachedMeters = 100;

  /// Retries of a route call that failed or found no route, per leg; then
  /// the map keeps its pins only (each call may be billed).
  static const int maxRouteRetries = 3;

  /// Shortest wait after a failed route call before the next one.
  static const Duration routeRetryDelay = Duration(seconds: 60);

  /// A move shorter than this (metres) is GPS noise: the car stays put.
  static const double jitterMeters = 5;

  /// A jump longer than this (metres) snaps instead of gliding (e.g. the
  /// first fix after the app was in the background).
  static const double snapMeters = 500;
}
