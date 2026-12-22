import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/fare_details.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:flutter_test/flutter_test.dart';

Ride _ride({BookingStatus? status, DriverStatus? driverStatus}) => Ride(
  id: 'b1',
  status: status,
  dispatch: RideDispatch(driverStatus: driverStatus),
  driverAmount: 111.71,
  fare: const RideFare(estimatedAmount: 152.91, payableAmount: 148.94),
  fareDetails: const FareDetails(total: 148.94),
);

void main() {
  test('completed ride shows the driver amount, never the rider fare', () {
    expect(_ride(status: BookingStatus.completed).driverEarning, 111.71);
  });

  test('no amount before the ride is completed', () {
    expect(_ride(driverStatus: DriverStatus.assigned).driverEarning, isNull);
    expect(_ride(status: BookingStatus.scheduled).driverEarning, isNull);
  });

  test('no amount on cancelled or rejected rides', () {
    expect(_ride(status: BookingStatus.cancelled).driverEarning, isNull);
    expect(_ride(driverStatus: DriverStatus.reject).driverEarning, isNull);
  });
}
