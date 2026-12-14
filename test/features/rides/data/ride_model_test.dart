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

  test('offer timing counts from now; the cache keeps its end', () {
    expect(RideModel.fromJson(json)!.dispatch.offer, isNull);
    final before = DateTime.now();
    // The server's clock is far from the phone's: only the remaining counts.
    final ride = RideModel.fromJson({
      ...json,
      'isOffer': true,
      'offerStartedAt': 1000,
      'offerExpiresAt': 1030,
      'offerDurationSeconds': 30,
      'offerRemainingSeconds': 20,
    })!;
    final offer = ride.dispatch.offer!;
    expect(offer.durationSeconds, 30);
    expect(offer.endsAt.difference(before).inSeconds, inInclusiveRange(19, 21));
    expect(ride.isOpenRequest, isTrue);
    expect(RideModel.fromJson(RideModel.fromEntity(ride).toJson()), ride);
    final expired = RideModel.fromJson({
      ...json,
      'isOffer': true,
      'offerRemainingSeconds': 0,
    })!;
    expect(expired.isOpenRequest, isFalse);
  });

  test('isOverdue parses, round-trips and shows only while scheduled', () {
    final ride = RideModel.fromJson({...json, 'isOverdue': true})!;
    expect(ride.isOverdue, isTrue);
    expect(ride.showsOverdue, isTrue);
    expect(RideModel.fromJson(RideModel.fromEntity(ride).toJson()), ride);
    final started = RideModel.fromJson({
      ...json,
      'isOverdue': true,
      'status': 'enRoute',
    })!;
    expect(started.showsOverdue, isFalse);
  });

  test('the start window parses, round-trips and is checked against now', () {
    final ride = RideModel.fromJson({
      ...json,
      'canStartRide': false,
      'rideStartAllowedAt': 1797505200,
    })!;
    final at = DateTime.fromMillisecondsSinceEpoch(1797505200 * 1000);
    expect(ride.canStartRide, isFalse);
    expect(ride.rideStartAllowedAt, at);
    expect(RideModel.fromJson(RideModel.fromEntity(ride).toJson()), ride);
    expect(ride.canStartAt(at.subtract(const Duration(minutes: 1))), isFalse);
    expect(ride.canStartAt(at), isTrue);
    expect(
      RideModel.fromJson({...json, 'canStartRide': true})!
          .canStartAt(at.subtract(const Duration(days: 1))),
      isTrue,
    );
  });

  test('toJson round-trips (cache)', () {
    final ride = RideModel.fromJson(json)!;
    expect(RideModel.fromJson(RideModel.fromEntity(ride).toJson()), ride);
  });
}
