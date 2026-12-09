import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/rides/data/models/ride_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'booking_list_fixture.dart';

void main() {
  final json =
      ((bookingListResponse['data']! as Map)['bookingList'] as List).single
          as Map<String, dynamic>;

  test('parses every field of a booking list item', () {
    final ride = RideModel.fromJson(json)!;
    expect(ride.id, 'b1');
    expect(ride.type, BookingType.pointToPoint);
    expect(ride.status, BookingStatus.scheduled);
    expect(ride.scheduledAt, isNotNull);
    expect(ride.rideStartAt, isNull);
    expect(ride.pickup, 'Pickup address');
    expect(ride.dropOffLocation?.latitude, closeTo(30.705, 0.001));
    expect(ride.dispatch.driverStatus, DriverStatus.assigned);
    expect(ride.dispatch.dispatchStatus, DispatchStatus.manual);
    expect(ride.cancellation.cancelledBy, isNull);
    expect(ride.payment.cardScheme, CardScheme.visa);
    expect(ride.payment.paymentStatus, PaymentStatus.hold);
    expect(ride.rider?.firstName, 'Rider Name');
    expect(ride.rider?.id, 'u1');
    expect(ride.driver?.vehiclePlateNumber, '8ABC123');
    expect(ride.driver?.currentLocation, isNotNull);
    expect(ride.driver?.currentLocationUpdatedAt, isNotNull);
    expect(ride.conversationId, 'd1.u1');
    expect(ride.updatedAt, isNotNull);
    expect(ride.cancellationBreakdown, isNull);
    final fare = ride.fareDetails!;
    expect(fare.total, 65);
    expect(fare.minimumFareApplied, isTrue);
    expect(fare.trip?.type, BookingType.pointToPoint);
    expect(fare.vehicle?.type, VehicleType.suv);
    expect(fare.charges.map((c) => c.type), [
      FareChargeKey.airportBooking,
      FareChargeKey.distance,
      FareChargeKey.minimumFareAdjustment,
    ]);
  });

  test('toJson round-trips (cache)', () {
    final ride = RideModel.fromJson(json)!;
    expect(RideModel.fromJson(RideModel.fromEntity(ride).toJson()), ride);
  });
}
