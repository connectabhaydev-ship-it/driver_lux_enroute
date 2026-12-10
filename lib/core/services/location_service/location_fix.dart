import 'package:meta/meta.dart';

import '../../constants/realtime_constants.dart';
import 'geo_point.dart';

/// One GPS reading: the [point] plus what the device reports with it.
/// Shared with the rider's map (heading, speed) and dispatch (accuracy,
/// time, mock flag).
@immutable
class LocationFix {
  const LocationFix({
    required this.point,
    required this.recordedAt,
    this.heading,
    this.speed,
    this.accuracy,
    this.isMock = false,
  });

  final GeoPoint point;

  /// When the device took the reading.
  final DateTime recordedAt;

  /// Direction of travel in degrees (0–360) from the GPS course; null when
  /// the device has none.
  final double? heading;

  /// Speed in m/s; null when the device has none.
  final double? speed;

  /// Horizontal accuracy in metres; null when the device has none.
  final double? accuracy;

  /// Android reported a mock (fake) location.
  final bool isMock;

  /// Standing still (speed reported and about zero). An unknown speed
  /// counts as moving.
  bool get isStopped =>
      (speed ?? double.infinity) <=
      RealtimeConstants.stoppedSpeedMetersPerSecond;

  /// This fix facing [heading] (null: keep the car's last heading).
  LocationFix withHeading(double? heading) => LocationFix(
    point: point,
    recordedAt: recordedAt,
    heading: heading,
    speed: speed,
    accuracy: accuracy,
    isMock: isMock,
  );
}
