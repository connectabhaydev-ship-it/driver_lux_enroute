import 'package:meta/meta.dart';

import '../services/location_service/geo_point.dart';

/// Google's encoded polyline format (Routes API `encodedPolyline`).
@immutable
abstract final class PolylineUtils {
  const PolylineUtils._();

  static const double _precision = 1e5;

  /// Decodes [encoded] into points (algorithm: developers.google.com/maps/
  /// documentation/utilities/polylinealgorithm).
  static List<GeoPoint> decode(String encoded) {
    final points = <GeoPoint>[];
    var index = 0;
    var lat = 0;
    var lng = 0;
    while (index < encoded.length) {
      for (var axis = 0; axis < 2; axis++) {
        var shift = 0;
        var result = 0;
        int byte;
        do {
          byte = encoded.codeUnitAt(index++) - 63;
          result |= (byte & 0x1f) << shift;
          shift += 5;
        } while (byte >= 0x20 && index < encoded.length);
        final delta = (result & 1) != 0 ? ~(result >> 1) : result >> 1;
        if (axis == 0) {
          lat += delta;
        } else {
          lng += delta;
        }
      }
      points.add(GeoPoint(lat / _precision, lng / _precision));
    }
    return points;
  }
}
