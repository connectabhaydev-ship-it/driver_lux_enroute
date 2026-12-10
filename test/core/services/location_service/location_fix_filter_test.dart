import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/location_service/location_fix.dart';
import 'package:driver_lux_enroute/core/services/location_service/location_fix_filter.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime(2026, 12, 10, 9);

LocationFix _fix(
  GeoPoint point, {
  int second = 0,
  double? heading,
  double? speed,
  double? accuracy = 5,
}) => LocationFix(
  point: point,
  recordedAt: _t0.add(Duration(seconds: second)),
  heading: heading,
  speed: speed,
  accuracy: accuracy,
);

void main() {
  const start = GeoPoint(30, 76);
  final first = _fix(start);

  test('the first usable fix is shown', () {
    expect(LocationFixFilter.next(null, first), same(first));
  });

  test('drops invalid and inaccurate fixes', () {
    expect(LocationFixFilter.next(null, _fix(const GeoPoint(0, 0))), isNull);
    expect(
      LocationFixFilter.next(null, _fix(const GeoPoint(double.nan, 76))),
      isNull,
    );
    expect(LocationFixFilter.next(null, _fix(start, accuracy: 80)), isNull);
  });

  test('a repeated fix is dropped; time stamps are not compared', () {
    final later = _fix(const GeoPoint(30.001, 76), second: 4);
    expect(LocationFixFilter.next(later, later), isNull);
    // Mock-location apps send stale times: the car still moves.
    expect(LocationFixFilter.next(later, first)?.point, start);
  });

  test('a move under the jitter threshold keeps the car put', () {
    expect(
      LocationFixFilter.next(
        first,
        _fix(const GeoPoint(30.00001, 76), second: 4),
      ),
      isNull,
    );
  });

  test('heading: from the fix, else the way the car moved', () {
    final withHeading = LocationFixFilter.next(
      first,
      _fix(const GeoPoint(30, 76.001), second: 4, heading: 80, speed: 10),
    );
    expect(withHeading?.heading, 80);

    final bearing = LocationFixFilter.next(
      first,
      _fix(const GeoPoint(30, 76.001), second: 4),
    );
    expect(bearing?.heading, closeTo(90, 0.1));
  });

  test('a stopped car keeps its last heading (null)', () {
    final stopped = LocationFixFilter.next(
      first,
      _fix(const GeoPoint(30.001, 76.001), second: 4, heading: 10, speed: 0),
    );
    expect(stopped, isNotNull);
    expect(stopped!.heading, isNull);
    expect(stopped.isStopped, isTrue);
  });
}
