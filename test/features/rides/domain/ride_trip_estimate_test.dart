import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:flutter_test/flutter_test.dart';

Ride _ride({
  BookingType type = BookingType.pointToPoint,
  RideFare fare = const RideFare(),
  bool dropOff = true,
}) => Ride(
  id: 'b1',
  type: type,
  fare: fare,
  pickupLocation: const GeoPoint(40.75, -73.98),
  dropOffLocation: dropOff ? const GeoPoint(40.70, -74.01) : null,
);

void main() {
  test('API values win over the route', () {
    final ride = _ride(
      fare: const RideFare(
        estimatedTimeTakenSecs: 720,
        estimatedMilesCovered: 2.3,
      ),
    );
    expect(ride.needsRouteEstimate, isFalse);
    expect(ride.tripEstimate(routeMinutes: 99, routeMiles: 99), (
      minutes: 12,
      miles: 2.3,
    ));
  });

  test('the route fills each missing value separately', () {
    final noTime = _ride(fare: const RideFare(estimatedMilesCovered: 2.3));
    expect(noTime.needsRouteEstimate, isTrue);
    expect(noTime.tripEstimate(routeMinutes: 10, routeMiles: 4), (
      minutes: 10,
      miles: 2.3,
    ));
    final none = _ride();
    expect(none.tripEstimate(routeMinutes: 10, routeMiles: 4), (
      minutes: 10,
      miles: 4,
    ));
  });

  test('hourly, a missing drop-off or a failed route stays hidden', () {
    for (final ride in [
      _ride(type: BookingType.hourly),
      _ride(dropOff: false),
    ]) {
      expect(ride.needsRouteEstimate, isFalse);
      expect(ride.tripEstimate(routeMinutes: 10, routeMiles: 4), (
        minutes: 0,
        miles: 0,
      ));
    }
    // Route failed: nothing to fill with.
    expect(_ride().tripEstimate(), (minutes: 0, miles: 0));
  });
}
