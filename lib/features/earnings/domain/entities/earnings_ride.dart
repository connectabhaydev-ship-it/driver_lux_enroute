import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import 'ride_cancellation.dart';
import 'ride_dispatch.dart';
import 'ride_fare.dart';
import 'ride_payment.dart';
import 'ride_vehicle.dart';

/// One ride in a payout week (a booking from `bookingList`), with what the
/// driver earned on it and its payout. Money, payment, cancellation and
/// dispatch are grouped in their own parts. Times in local time.
@immutable
class EarningsRide extends Equatable {
  const EarningsRide({
    required this.id,
    this.ticketId,
    this.userId,
    this.type,
    this.status,
    this.note,
    this.scheduledAt,
    this.rideStartAt,
    this.rideEndAt,
    this.driverArrivedAt,
    this.vehicleBoarded = false,
    this.pickup,
    this.pickupLocation,
    this.dropOff,
    this.dropOffLocation,
    this.sourceDestHistory = const [],
    this.isBookingRouteModify = false,
    this.isUpdated = false,
    this.isAirportBooking = false,
    this.isMeetAndGreetService = false,
    this.hasBoosterSeat = false,
    this.airportTerminalDetails,
    this.flightNumber,
    this.meetAndGreetUserName,
    this.vehicleId,
    this.vehicle,
    this.fare = const RideFare(),
    this.payment = const RidePayment(),
    this.cancellation = const RideCancellation(),
    this.dispatch = const RideDispatch(),
    this.driverAmount,
    this.driverPaymentId,
    this.driverPaymentStatus,
    this.paidOutAt,
    this.driverRatingId,
    this.userRatingId,
    this.isRatingSkippedByUser = false,
    this.isRatingSkippedByDriver = false,
    this.isDefaultBooking = false,
    this.useReferralCode = false,
    this.referralCode,
    this.couponCode,
    this.couponId,
    this.couponDetails = const {},
    this.createdAt,
    this.insertedAt,
  });

  /// `bookingId` (same as `_id`).
  final String id;

  /// Short code shown to riders and support (`PK1JCFZJ`).
  final String? ticketId;
  final String? userId;

  /// Null when the server sent an unknown value.
  final BookingType? type;
  final BookingStatus? status;
  final String? note;

  final DateTime? scheduledAt;
  final DateTime? rideStartAt;
  final DateTime? rideEndAt;
  final DateTime? driverArrivedAt;
  final bool vehicleBoarded;

  /// `sourceName` / `sourceLocation`.
  final String? pickup;
  final GeoPoint? pickupLocation;

  /// `destName` / `destLocation`; null for hourly rides.
  final String? dropOff;
  final GeoPoint? dropOffLocation;

  /// Route changes (shape not documented).
  final List<Map<String, dynamic>> sourceDestHistory;
  final bool isBookingRouteModify;
  final bool isUpdated;

  /// Airport pickup extras.
  final bool isAirportBooking;
  final bool isMeetAndGreetService;
  final bool hasBoosterSeat;
  final String? airportTerminalDetails;
  final String? flightNumber;
  final String? meetAndGreetUserName;

  final String? vehicleId;

  /// `vehicleDetails`; null when not sent.
  final RideVehicle? vehicle;

  final RideFare fare;
  final RidePayment payment;
  final RideCancellation cancellation;
  final RideDispatch dispatch;

  /// What the driver earns for this ride, its payout record and status, and
  /// when it was transferred (`driverPaymentTransferDate`).
  final num? driverAmount;
  final String? driverPaymentId;
  final DriverPayoutStatus? driverPaymentStatus;
  final DateTime? paidOutAt;

  final String? driverRatingId;
  final String? userRatingId;
  final bool isRatingSkippedByUser;
  final bool isRatingSkippedByDriver;
  final bool isDefaultBooking;

  final bool useReferralCode;
  final String? referralCode;
  final String? couponCode;
  final String? couponId;

  /// Shape not documented; empty without a coupon.
  final Map<String, dynamic> couponDetails;

  /// `creationDate` and `insertDate`.
  final DateTime? createdAt;
  final DateTime? insertedAt;

  /// The time shown on the card: the pickup time, else when the ride started.
  DateTime? get shownAt => scheduledAt ?? rideStartAt;

  @override
  List<Object?> get props => [
    id,
    ticketId,
    userId,
    type,
    status,
    note,
    scheduledAt,
    rideStartAt,
    rideEndAt,
    driverArrivedAt,
    vehicleBoarded,
    pickup,
    pickupLocation,
    dropOff,
    dropOffLocation,
    sourceDestHistory,
    isBookingRouteModify,
    isUpdated,
    isAirportBooking,
    isMeetAndGreetService,
    hasBoosterSeat,
    airportTerminalDetails,
    flightNumber,
    meetAndGreetUserName,
    vehicleId,
    vehicle,
    fare,
    payment,
    cancellation,
    dispatch,
    driverAmount,
    driverPaymentId,
    driverPaymentStatus,
    paidOutAt,
    driverRatingId,
    userRatingId,
    isRatingSkippedByUser,
    isRatingSkippedByDriver,
    isDefaultBooking,
    useReferralCode,
    referralCode,
    couponCode,
    couponId,
    couponDetails,
    createdAt,
    insertedAt,
  ];
}
