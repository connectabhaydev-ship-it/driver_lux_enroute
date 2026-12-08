import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/features/earnings/data/models/earnings_ride_model.dart';
import 'package:driver_lux_enroute/features/earnings/data/models/earnings_week_details_model.dart';
import 'package:driver_lux_enroute/features/earnings/data/models/earnings_week_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shapes copied from real Driver Payments responses (2026-12-08).
const _week = {
  'totalAmount': 63,
  'paidAmount': 63,
  'pendingAmount': 0,
  'totalBookings': 3,
  'transferDate': 1796734713,
  'status': 'paid',
  'weekString': 'Sep 28 2026 to Oct 04 2026',
};

const _ride = {
  '_id': '6abd35300fccd19b43c43680',
  'userId': 'u1',
  'ticketId': 'PK1JCFZJ',
  'note': '',
  'scheduledEpoch': 1790871194,
  'rideStartEpoch': 1790784935,
  'rideEndEpoch': 1790784973,
  'driverArrivedAt': 1790784917,
  'bookedHours': 0,
  'payableAmount': 100,
  'totalPayableAmount': 100,
  'timeTaken': 38,
  'milesCovered': 0.008,
  'estimatedAmount': 100,
  'estimatedTimeTaken': 867,
  'estimatedMilesCovered': 4.26,
  'payableAmountBreakdown': [
    {'type': 'baseFare', 'isCalculated': true, 'amount': 50},
    {
      'type': 'pickDropMinimum',
      'isCalculated': false,
      'amount': 100,
      'timeTakenMins': 0.63,
      'milesCovered': 0.008,
    },
  ],
  'estimatedAmountBreakdown': [
    {'type': 'baseFare', 'isCalculated': true, 'amount': 50},
  ],
  'freeWaitingMins': 15,
  'cardId': 'c1',
  'vehicleId': 'v1',
  'transactionStatusForTip': 'notPaid',
  'transactionStatus': 'failure',
  'refundStatus': 'noRefund',
  'status': 'completed',
  'sourceName': 'World Tech Tower',
  'destName': 'CP67',
  'driverId': 'd1',
  'driverAllocatedAt': 1790784835,
  'isDriverAllocated': true,
  'driverStatus': 'accept',
  'driverAmount': 0.32,
  'driverPaymentId': 'p1',
  'dispatchStatus': 'accepted',
  'dispatchRound': 1,
  'isRatingSkippedByUser': true,
  'type': 'pickupDropOff',
  'vehicleDetails': {
    'vehicleImage': 'https://example.com/v.jpeg',
    'passengerCapacity': '4',
    'luggageCapacity': '5',
    'mode': ['hourly', 'pickupDropOff'],
    'basePrice': 50,
    'status': 'active',
    '_id': 'v1',
    'vehicleName': 'wrangler',
    'vehicleType': 'suv',
    'creationDate': '2026-09-24T12:00:39.390Z',
    'insertDate': 1790251239,
    '__v': 0,
  },
  'maskedCard': 'XXXX-XXXX-XXXX-4242',
  'cardScheme': 'visa',
  'sourceLocation': {'lat': 30.706187, 'lng': 76.6845156},
  'destLocation': {'lng': 76.7231774, 'lat': 30.6777763},
  'couponDetails': <String, dynamic>{},
  'insertDate': 1790784816,
  'creationDate': '2026-09-30T16:13:36.061Z',
  'paymentStatus': 'captureSuccessfull',
  'expiryMonth': '08',
  'expiryYear': '30',
  'amountDue': 0,
  'initialCaptureSuccess': true,
  'driverPaymentStatus': 'paid',
  'bookingId': '6abd35300fccd19b43c43680',
  'driverPaymentTransferDate': 1796734713,
};

void main() {
  test('weekly summary item reads every field', () {
    final week = EarningsWeekModel.fromJson(_week)!;
    expect(week.totalAmount, 63);
    expect(week.paidAmount, 63);
    expect(week.pendingAmount, 0);
    expect(week.totalBookings, 3);
    expect(week.transferredAt, isNotNull);
    expect(week.status, DriverPayoutStatus.paid);
    expect(week.startsOn, DateTime(2026, 9, 28));
    expect(week.endsOn, DateTime(2026, 10, 4));
    expect(EarningsWeekModel.fromJson(week.toJson()), week);
  });

  test('weekly details booking reads every group', () {
    final details = EarningsWeekDetailsModel.fromJson(const {
      'totalDriverAmount': 63,
      'bookingList': [_ride],
    }, weekString: 'w');
    final ride = details.rides.single;
    expect(details.totalDriverAmount, 63);
    expect(ride.id, '6abd35300fccd19b43c43680');
    expect(ride.type, BookingType.pointToPoint);
    expect(ride.pickupLocation, const GeoPoint(30.706187, 76.6845156));
    expect(
      ride.fare.payableBreakdown.last.type,
      FareComponentType.pickDropMinimum,
    );
    expect(ride.fare.payableBreakdown.last.isCalculated, isFalse);
    expect(ride.payment.paymentStatus, PaymentStatus.captured);
    expect(ride.payment.cardScheme, CardScheme.visa);
    expect(ride.payment.expiryMonth, 8);
    expect(ride.payment.transactionStatusForTip, TipStatus.notPaid);
    expect(ride.cancellation.refundStatus, RefundStatus.noRefund);
    expect(ride.dispatch.driverStatus, DriverStatus.accept);
    expect(ride.dispatch.dispatchStatus, DispatchStatus.accepted);
    expect(ride.vehicle?.modes, [BookingType.pointToPoint, BookingType.hourly]);
    expect(ride.vehicle?.passengerCapacity, 4);
    expect(ride.driverAmount, 0.32);
    expect(ride.driverPaymentStatus, DriverPayoutStatus.paid);
    expect(ride.paidOutAt, isNotNull);
    expect(ride.note, isNull);
    // The cache writes every field back.
    expect(
      EarningsRideModel.fromJson(EarningsRideModel.fromEntity(ride).toJson()),
      ride,
    );
    expect(
      EarningsWeekDetailsModel.fromJson(
        EarningsWeekDetailsModel.fromEntity(details).toJson(),
        weekString: 'w',
      ),
      details,
    );
  });

  test('summary is sorted newest first (the API sends oldest first)', () {
    final weeks = EarningsWeekModel.listFromJson([
      _week,
      {..._week, 'weekString': 'Oct 05 2026 to Oct 11 2026'},
      {..._week, 'weekString': 'odd'},
    ]);
    expect(weeks.map((w) => w.weekString), [
      'Oct 05 2026 to Oct 11 2026',
      'Sep 28 2026 to Oct 04 2026',
      'odd',
    ]);
  });
}
