import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../services/location_service/geo_point.dart';

/// The point on a segment nearest to another point.
@immutable
class SegmentMatch {
  const SegmentMatch({
    required this.point,
    required this.fraction,
    required this.distance,
  });

  final GeoPoint point;

  /// Where [point] lies on the segment: 0 at its start, 1 at its end.
  final double fraction;

  /// Metres from the other point to [point].
  final double distance;
}

/// Distances, bearings and interpolation on [GeoPoint]s (live tracking).
@immutable
abstract final class GeoUtils {
  const GeoUtils._();

  /// Mean Earth radius (metres).
  static const double earthRadiusMeters = 6371008.8;

  static const double _fullTurn = 360;
  static const double _halfTurn = 180;
  static const double _maxLatitude = 90;
  static const double _maxLongitude = 180;

  static double _rad(double degrees) => degrees * math.pi / _halfTurn;
  static double _deg(double radians) => radians * _halfTurn / math.pi;

  /// A usable fix: finite, in range and not the `0,0` of a missing reading.
  static bool isValid(GeoPoint p) =>
      p.latitude.isFinite &&
      p.longitude.isFinite &&
      p.latitude.abs() <= _maxLatitude &&
      p.longitude.abs() <= _maxLongitude &&
      !(p.latitude == 0 && p.longitude == 0);

  /// Great-circle distance in metres (haversine).
  static double distance(GeoPoint a, GeoPoint b) {
    final dLat = _rad(b.latitude - a.latitude);
    final dLng = _rad(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(a.latitude)) *
            math.cos(_rad(b.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Initial bearing from [from] to [to], degrees clockwise from north
  /// (0–360).
  static double bearing(GeoPoint from, GeoPoint to) {
    final lat1 = _rad(from.latitude);
    final lat2 = _rad(to.latitude);
    final dLng = _rad(to.longitude - from.longitude);
    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return (_deg(math.atan2(y, x)) + _fullTurn) % _fullTurn;
  }

  /// The point a fraction [t] of the way from [a] to [b] (straight line;
  /// fine over the few hundred metres between fixes).
  static GeoPoint lerp(GeoPoint a, GeoPoint b, double t) => GeoPoint(
    a.latitude + (b.latitude - a.latitude) * t,
    a.longitude + (b.longitude - a.longitude) * t,
  );

  /// The heading a fraction [t] of the way from [from] to [to], turning the
  /// short way round (350° → 10° passes north, not south). Null when
  /// neither is known; one unknown keeps the other.
  static double? turn(double? from, double? to, double t) {
    if (from == null || to == null) return to ?? from;
    final delta = (to - from + _fullTurn + _halfTurn) % _fullTurn - _halfTurn;
    return (from + delta * t) % _fullTurn;
  }

  /// The point on segment [a]–[b] nearest to [p]. Uses a flat projection
  /// around [p], exact enough for route segments.
  static SegmentMatch nearestOnSegment(GeoPoint p, GeoPoint a, GeoPoint b) {
    final metresPerLng = math.cos(_rad(p.latitude));
    double x(GeoPoint q) => (q.longitude - p.longitude) * metresPerLng;
    double y(GeoPoint q) => q.latitude - p.latitude;
    final (ax, ay, bx, by) = (x(a), y(a), x(b), y(b));
    final (dx, dy) = (bx - ax, by - ay);
    final lengthSquared = dx * dx + dy * dy;
    final t = lengthSquared == 0
        ? 0.0
        : (-(ax * dx + ay * dy) / lengthSquared).clamp(0.0, 1.0);
    final point = lerp(a, b, t);
    return SegmentMatch(
      point: point,
      fraction: t,
      distance: distance(p, point),
    );
  }
}
