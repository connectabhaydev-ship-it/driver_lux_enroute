import 'package:meta/meta.dart';

import '../../constants/tracking_constants.dart';
import '../../utils/geo_utils.dart';
import '../location_service/geo_point.dart';

/// How far a car has come along a route ([points], fetched once), so only
/// the part still ahead ([remaining]) is drawn. Advanced once per location
/// fix ([advance]), never per animation frame.
///
/// Matching only goes forward: a fix is matched first within
/// [TrackingConstants.matchAheadMeters] ahead of the last match, so GPS
/// noise, a car turning back or a loop passing near a later part of the
/// route never removes the route still ahead. A car off the route leaves it
/// as it is, until it reaches the end ([advance] with `clearAtEnd`).
@immutable
class RouteProgress {
  /// The start of [points]: nothing travelled yet.
  RouteProgress.start(
    List<GeoPoint> points, {
    required GeoPoint to,
    GeoPoint? from,
    num distanceMeters = 0,
    int durationSeconds = 0,
  }) : this._(
         points: List.unmodifiable(points),
         to: to,
         from: from,
         distanceMeters: distanceMeters,
         durationSeconds: durationSeconds,
       );

  RouteProgress._({
    required this.points,
    required this.to,
    this.from,
    this.distanceMeters = 0,
    this.durationSeconds = 0,
    this.segment = 0,
    this.fraction = 0,
    this.reached = false,
  }) : remaining = reached ? const [] : _remaining(points, segment, fraction);

  /// The whole route, as fetched.
  final List<GeoPoint> points;

  /// The end the route was fetched for (pickup or drop-off); a new end
  /// needs a new route.
  final GeoPoint to;

  /// The fixed start the route was fetched for (the pickup); null when it
  /// starts at the driver's live position, which moves all the time.
  final GeoPoint? from;

  /// The whole route's length and drive time, as fetched (0: not sent).
  final num distanceMeters;
  final int durationSeconds;

  /// Fetched for these ends: same [to], and the same fixed start when both
  /// have one.
  bool fetchedFor(GeoPoint to, {GeoPoint? from}) =>
      to == this.to && (from == null || this.from == null || from == this.from);

  /// Index in [points] where the segment the car is on starts.
  final int segment;

  /// How far along that segment the car is (0–1).
  final double fraction;

  /// The car reached [to]: nothing is ahead any more, wherever it goes next.
  final bool reached;

  /// The car's matched point, then the rest of the route; empty once
  /// [reached].
  final List<GeoPoint> remaining;

  static List<GeoPoint> _remaining(
    List<GeoPoint> points,
    int segment,
    double fraction,
  ) {
    if (points.length < 2) return points;
    return List.unmodifiable([
      GeoUtils.lerp(points[segment], points[segment + 1], fraction),
      ...points.skip(segment + 1),
    ]);
  }

  /// Moves on to [fix]: matched near the last match first, else anywhere
  /// further on (e.g. after the app was in the background); not matched,
  /// the car is off the route and nothing is removed. With [clearAtEnd] the
  /// whole line goes once the car reaches [to], also by another road.
  RouteProgress advance(GeoPoint fix, {bool clearAtEnd = false}) {
    if (reached || points.length < 2) return this;
    final match =
        _match(fix, within: TrackingConstants.matchAheadMeters) ??
        _match(fix, within: double.infinity, first: true);
    final atEnd =
        clearAtEnd &&
        GeoUtils.distance(fix, to) <= TrackingConstants.reachedMeters;
    if (match == null) return atEnd ? _at(segment, fraction, true) : this;
    // The end of one segment is the start of the next: one form only.
    final (index, at) = match.$2 >= 1 && match.$1 < points.length - 2
        ? (match.$1 + 1, 0.0)
        : match;
    // On the route but only passing the end (it turns back further on): the
    // rest is still to drive.
    if (atEnd && _endsWithin(TrackingConstants.matchAheadMeters, index, at)) {
      return _at(index, at, true);
    }
    if (index == segment && at == fraction) return this;
    return _at(index, at, false);
  }

  RouteProgress _at(int segment, double fraction, bool reached) =>
      RouteProgress._(
        points: points,
        to: to,
        from: from,
        distanceMeters: distanceMeters,
        durationSeconds: durationSeconds,
        segment: segment,
        fraction: fraction,
        reached: reached,
      );

  /// At most [meters] of route are left from this point on it.
  bool _endsWithin(double meters, int segment, double fraction) {
    final rest = _remaining(points, segment, fraction);
    var length = 0.0;
    for (var i = 0; i < rest.length - 1 && length <= meters; i++) {
      length += GeoUtils.distance(rest[i], rest[i + 1]);
    }
    return length <= meters;
  }

  /// The nearest on-route point to [fix] from the last match up to
  /// [within] metres further along (with [first], the first one found).
  (int, double)? _match(
    GeoPoint fix, {
    required double within,
    bool first = false,
  }) {
    (int, double)? best;
    var bestDistance = TrackingConstants.onRouteMeters;
    var ahead = 0.0;
    for (var i = segment; i < points.length - 1; i++) {
      if (ahead > within) break;
      final (a, b) = (points[i], points[i + 1]);
      var hit = GeoUtils.nearestOnSegment(fix, a, b);
      // Never back along the segment the car is on.
      if (i == segment && hit.fraction < fraction) {
        final at = GeoUtils.lerp(a, b, fraction);
        hit = SegmentMatch(
          point: at,
          fraction: fraction,
          distance: GeoUtils.distance(fix, at),
        );
      }
      if (hit.distance <= bestDistance) {
        best = (i, hit.fraction);
        bestDistance = hit.distance;
        if (first) return best;
      }
      final length = GeoUtils.distance(a, b);
      ahead += i == segment ? length * (1 - fraction) : length;
    }
    return best;
  }

  /// The route and the end it was fetched for (progress is not stored:
  /// the next fix finds it again).
  Map<String, dynamic> toJson() => {
    'points': [for (final p in points) p.toJson()],
    'to': to.toJson(),
    'from': from?.toJson(),
    'distanceMeters': distanceMeters,
    'durationSeconds': durationSeconds,
  };

  /// Null on bad data, or on a cache from before the route's length and
  /// time were stored (refetched once).
  static RouteProgress? fromJson(Object? json) {
    if (json is! Map) return null;
    final (points, to, from) = (json['points'], json['to'], json['from']);
    final (meters, seconds) = (json['distanceMeters'], json['durationSeconds']);
    if (points is! List || to is! Map || meters is! num || seconds is! num) {
      return null;
    }
    try {
      return RouteProgress.start(
        [
          for (final p in points)
            GeoPoint.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
        to: GeoPoint.fromJson(Map<String, dynamic>.from(to)),
        from: from is Map
            ? GeoPoint.fromJson(Map<String, dynamic>.from(from))
            : null,
        distanceMeters: meters,
        durationSeconds: seconds.toInt(),
      );
    } on Object {
      return null;
    }
  }
}
