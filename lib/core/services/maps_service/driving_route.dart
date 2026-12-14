import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../enums/distance_unit.dart';
import '../location_service/geo_point.dart';

/// A driving route from the Routes API: the path, its length and the
/// estimated drive time. [none] when no route was found.
@immutable
class DrivingRoute extends Equatable {
  const DrivingRoute({
    this.points = const [],
    this.distanceMeters = 0,
    this.durationSeconds = 0,
  });

  /// No route (not fetched yet, not found or failed).
  static const DrivingRoute none = DrivingRoute();

  final List<GeoPoint> points;

  /// Route length (`distanceMeters`); 0 when not sent.
  final num distanceMeters;

  /// Drive time with traffic-unaware routing (`duration`); 0 when not sent.
  final int durationSeconds;

  bool get isEmpty => points.isEmpty;

  /// [durationSeconds] in whole minutes.
  int get minutes => (durationSeconds / Duration.secondsPerMinute).round();

  /// [distanceMeters] in miles (the unit trips are metered in).
  double get miles => DistanceUnit.milesFromMeters(distanceMeters).toDouble();

  @override
  List<Object?> get props => [points, distanceMeters, durationSeconds];
}
