import 'package:meta/meta.dart';

import '../../../network/constants/google_maps_endpoints.dart';
import '../../location_service/geo_point.dart';

/// Body of the Routes API `computeRoutes` call: a driving route from
/// [origin] to [destination], with the full-detail line.
@immutable
class ComputeRouteRequestModel {
  const ComputeRouteRequestModel({
    required this.origin,
    required this.destination,
  });

  final GeoPoint origin;
  final GeoPoint destination;

  Map<String, dynamic> toJson() => {
    'origin': _waypoint(origin),
    'destination': _waypoint(destination),
    'travelMode': GoogleMapsEndpoints.travelModeDrive,
    'polylineQuality': GoogleMapsEndpoints.polylineQualityHigh,
  };

  static Map<String, dynamic> _waypoint(GeoPoint point) => {
    'location': {'latLng': point.toJson()},
  };
}
