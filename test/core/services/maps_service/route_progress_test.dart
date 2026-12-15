import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/route_progress.dart';
import 'package:flutter_test/flutter_test.dart';

/// [n] points north from 30,76, about 111 m apart.
List<GeoPoint> northRoute(int n) => [
  for (var i = 0; i < n; i++) GeoPoint(30 + i * 0.001, 76),
];

void main() {
  final points = northRoute(21);
  RouteProgress start() => RouteProgress.start(points, to: points.last);

  test('starts with the whole route ahead', () {
    expect(start().remaining, points);
  });

  test('cuts off the travelled part; the car point leads the rest', () {
    final p = start().advance(const GeoPoint(30.0035, 76));
    expect(p.segment, 3);
    expect(p.remaining.first.latitude, closeTo(30.0035, 1e-9));
    expect(p.remaining.length, points.length - 3);
    expect(p.remaining.last, points.last);
  });

  test('GPS noise beside the road still matches', () {
    final p = start().advance(const GeoPoint(30.002, 76.0003));
    expect(p.segment, 2);
  });

  test('never goes back: a fix behind leaves the route ahead as it is', () {
    final at5 = start().advance(const GeoPoint(30.005, 76));
    final back = at5.advance(const GeoPoint(30.0049, 76));
    expect(back.segment, at5.segment);
    expect(back.fraction, at5.fraction);
    expect(back.remaining.length, at5.remaining.length);
  });

  test('off the route nothing changes; back on it further on, it goes on', () {
    final at10 = start().advance(const GeoPoint(30.01, 76));
    for (final off in const [GeoPoint(30.002, 76), GeoPoint(30.012, 76.01)]) {
      expect(identical(at10.advance(off), at10), isTrue);
    }
    expect(at10.advance(const GeoPoint(30.011, 76)).segment, 11);
  });

  test('a loop passing near the start does not cut the future route', () {
    // North 5 points, east, then back south 30 m east of the way up.
    final loop = [
      ...northRoute(6),
      const GeoPoint(30.005, 76.0003),
      for (var i = 4; i >= 0; i--) GeoPoint(30 + i * 0.001, 76.0003),
    ];
    final p = RouteProgress.start(
      loop,
      to: loop.last,
    ).advance(const GeoPoint(30.0002, 76.0002));
    expect(p.segment, 0);
    expect(p.remaining.length, loop.length);
  });

  test('a fix far ahead (after a gap) still matches further on', () {
    final p = start().advance(const GeoPoint(30.015, 76));
    expect(p.segment, 15);
  });

  test('an unchanged fix returns the same progress (no new state)', () {
    final p = start().advance(const GeoPoint(30.003, 76));
    expect(identical(p.advance(const GeoPoint(30.003, 76)), p), isTrue);
  });

  group('clearAtEnd', () {
    // The pin is about 77 m east of where the line ends.
    const pin = GeoPoint(30.02, 76.0008);
    RouteProgress toPin() => RouteProgress.start(points, to: pin);

    test('the end reached by another road removes the whole line', () {
      final p = toPin().advance(pin, clearAtEnd: true);
      expect(p.reached, isTrue);
      expect(p.remaining, isEmpty);
      // It stays gone, also when the car moves on.
      expect(identical(p.advance(points[3], clearAtEnd: true), p), isTrue);
    });

    test('the end reached along the line removes it too', () {
      final p = start().advance(points.last, clearAtEnd: true);
      expect(p.remaining, isEmpty);
    });

    test('off the line and not there yet, the line stays', () {
      final p = toPin();
      const off = GeoPoint(30.02, 76.003);
      expect(identical(p.advance(off, clearAtEnd: true), p), isTrue);
    });

    test('passing the end on the way to a later turn keeps the rest', () {
      // Up the road past the end, then back down the other side to it.
      final uTurn = [
        ...points,
        const GeoPoint(30.02, 76.0006),
        for (var i = 19; i >= 10; i--) GeoPoint(30 + i * 0.001, 76.0006),
      ];
      var p = RouteProgress.start(uTurn, to: uTurn.last);
      for (final at in points.take(11)) {
        p = p.advance(at, clearAtEnd: true);
      }
      expect(p.reached, isFalse);
      expect(p.remaining.length, greaterThan(10));
    });

    test('without it the end changes nothing', () {
      final p = toPin();
      expect(identical(p.advance(pin), p), isTrue);
    });
  });

  test('json keeps the route and its end, not the progress', () {
    final p = start().advance(const GeoPoint(30.003, 76));
    final back = RouteProgress.fromJson(p.toJson())!;
    expect(back.points, points);
    expect(back.to, points.last);
    expect(back.segment, 0);
    expect(RouteProgress.fromJson({'points': 'x'}), isNull);
  });

  test('json keeps the length and drive time, through progress', () {
    final p = RouteProgress.start(
      points,
      to: points.last,
      distanceMeters: 3218.688,
      durationSeconds: 600,
    ).advance(const GeoPoint(30.003, 76));
    final back = RouteProgress.fromJson(p.toJson())!;
    expect(back.distanceMeters, 3218.688);
    expect(back.durationSeconds, 600);
    // A cache from before they were stored is dropped (refetched once).
    final old = p.toJson()
      ..remove('distanceMeters')
      ..remove('durationSeconds');
    expect(RouteProgress.fromJson(old), isNull);
  });

  test('a fixed start is kept and checked; a live start is not', () {
    final fixed = RouteProgress.start(points, to: points.last, from: points[0]);
    final back = RouteProgress.fromJson(fixed.toJson())!;
    expect(back.from, points.first);
    expect(back.fetchedFor(points.last, from: points.first), isTrue);
    expect(back.fetchedFor(points.last, from: points[1]), isFalse);
    expect(start().fetchedFor(points.last, from: points[1]), isTrue);
    expect(start().fetchedFor(points[1]), isFalse);
  });
}
