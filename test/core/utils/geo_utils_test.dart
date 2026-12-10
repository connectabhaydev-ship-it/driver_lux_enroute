import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/utils/geo_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const origin = GeoPoint(30, 76);

  test('distance: 0.001° of latitude is about 111 m', () {
    expect(
      GeoUtils.distance(origin, const GeoPoint(30.001, 76)),
      closeTo(111.2, 0.5),
    );
    expect(GeoUtils.distance(origin, origin), 0);
  });

  test('bearing: north, east, south, west', () {
    expect(
      GeoUtils.bearing(origin, const GeoPoint(30.01, 76)),
      closeTo(0, 0.01),
    );
    expect(
      GeoUtils.bearing(origin, const GeoPoint(30, 76.01)),
      closeTo(90, 0.01),
    );
    expect(
      GeoUtils.bearing(origin, const GeoPoint(29.99, 76)),
      closeTo(180, 0.01),
    );
    expect(
      GeoUtils.bearing(origin, const GeoPoint(30, 75.99)),
      closeTo(270, 0.01),
    );
  });

  test('turn goes the short way round across north', () {
    expect(GeoUtils.turn(350, 10, 0.5), closeTo(0, 1e-9));
    expect(GeoUtils.turn(10, 350, 0.25), closeTo(5, 1e-9));
    expect(GeoUtils.turn(90, 180, 1), 180);
    expect(GeoUtils.turn(null, 45, 0.5), 45);
    expect(GeoUtils.turn(45, null, 0.5), 45);
  });

  test('lerp is linear', () {
    expect(
      GeoUtils.lerp(origin, const GeoPoint(31, 77), 0.5),
      const GeoPoint(30.5, 76.5),
    );
  });

  test('isValid rejects 0,0, out of range and NaN', () {
    expect(GeoUtils.isValid(origin), isTrue);
    expect(GeoUtils.isValid(const GeoPoint(0, 0)), isFalse);
    expect(GeoUtils.isValid(const GeoPoint(91, 0)), isFalse);
    expect(GeoUtils.isValid(const GeoPoint(double.nan, 1)), isFalse);
  });

  test('nearestOnSegment projects and clamps to the ends', () {
    const a = GeoPoint(30, 76);
    const b = GeoPoint(30.002, 76);
    final mid = GeoUtils.nearestOnSegment(
      const GeoPoint(30.001, 76.0002),
      a,
      b,
    );
    expect(mid.fraction, closeTo(0.5, 1e-6));
    expect(mid.distance, closeTo(19.3, 0.5));
    final before = GeoUtils.nearestOnSegment(const GeoPoint(29.999, 76), a, b);
    expect(before.fraction, 0);
    expect(before.point, a);
  });
}
