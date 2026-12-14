import 'package:driver_lux_enroute/core/enums/distance_unit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('miles pass through as the API sends them', () {
    expect(DistanceUnit.miles.fromMiles(2.32), 2.32);
  });

  test('kilometres convert from miles', () {
    expect(DistanceUnit.kilometres.fromMiles(1), closeTo(1.609344, 1e-9));
  });
}
