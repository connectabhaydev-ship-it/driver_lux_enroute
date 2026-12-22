import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import 'cancellation_breakdown.dart';
import 'fare_details.dart';
import 'ride_cancellation.dart';
import 'ride_dispatch.dart';
import 'ride_driver.dart';
import 'ride_fare.dart';
import 'ride_payment.dart';
import 'ride_rider.dart';
import 'ride_vehicle.dart';

/// A booking from `bookingList` (upcoming rides, payout weeks): its rider,
/// driver, route, what the driver earns on it and its payout. Money, payment,
/// cancellation and dispatch are grouped in their own parts. Times in local
/// time.
@immutable
class Ride extends Equatable {
  const Ride({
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
    this.isOverdue = false,
    this.canStartRide = false,
    this.rideStartAllowedAt,
    this.useReferralCode = false,
    this.referralCode,
    this.couponCode,
    this.couponId,
    this.couponDetails = const {},
    this.rider,
    this.driver,
    this.ratingByDriver = const {},
    this.ratingByUser = const {},
    this.conversationId,
    this.fareDetails,
    this.cancellationBreakdown,
    this.createdAt,
    this.insertedAt,
    this.updatedAt,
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

  /// Still `scheduled` 15+ minutes after pickup: the ride hasn't started.
  final bool isOverdue;

  /// The API's `canStartRide`: accepted and at most 60 minutes before
  /// pickup, worked out when the list loaded.
  final bool canStartRide;

  /// The earliest time the ride can be started (`rideStartAllowedAt`).
  final DateTime? rideStartAllowedAt;

  final bool useReferralCode;
  final String? referralCode;
  final String? couponCode;
  final String? couponId;

  /// Shape not documented; empty without a coupon.
  final Map<String, dynamic> couponDetails;

  /// `userDetails` and `driverDetails`; null when not sent.
  final RideRider? rider;
  final RideDriver? driver;

  /// The ratings given on this ride (shape not documented; empty until rated).
  final Map<String, dynamic> ratingByDriver;
  final Map<String, dynamic> ratingByUser;

  /// Chat thread with the rider (`<driverId>.<userId>`).
  final String? conversationId;

  /// `fareBreakdown`: the itemised fare; null when not sent.
  final FareDetails? fareDetails;

  /// The fee bill of a cancelled ride; null otherwise.
  final CancellationBreakdown? cancellationBreakdown;

  /// `creationDate`, `insertDate` and `updatedAt`.
  final DateTime? createdAt;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  /// The time shown on the card: the pickup time, else when the ride started.
  DateTime? get shownAt => scheduledAt ?? rideStartAt;

  /// Trip length in minutes (`timeTaken` is in seconds, e.g. 709 → 12): the
  /// actual one once the ride ends, else `estimatedTimeTaken`; 0 while unknown.
  /// The API sends the actual value as 0 until then, so 0 falls back too.
  int get tripMinutes =>
      (_known(fare.timeTakenSecs, fare.estimatedTimeTakenSecs) /
              Duration.secondsPerMinute)
          .round();

  /// Trip distance in miles (the API's unit), actual else
  /// `estimatedMilesCovered`; 0 while unknown.
  num get tripMiles => _known(fare.milesCovered, fare.estimatedMilesCovered);

  /// The API lacks the time or the distance (0), and a pickup → drop-off
  /// route can fill it: both ends known, not hourly.
  bool get needsRouteEstimate =>
      !(type?.isHourly ?? false) &&
      pickupLocation != null &&
      dropOffLocation != null &&
      (tripMinutes <= 0 || tripMiles <= 0);

  /// [tripMinutes] and [tripMiles], each one the API lacks (0) taken from
  /// the app's pickup → drop-off route ([routeMinutes], [routeMiles]) when
  /// [needsRouteEstimate]; still 0 (hidden) when the route has none either.
  ({int minutes, num miles}) tripEstimate({
    int routeMinutes = 0,
    num routeMiles = 0,
  }) {
    final (minutes, miles) = (tripMinutes, tripMiles);
    if (!needsRouteEstimate) return (minutes: minutes, miles: miles);
    return (
      minutes: minutes > 0 ? minutes : routeMinutes,
      miles: miles > 0 ? miles : routeMiles,
    );
  }

  /// [actual] when the API has set it (above 0), else [estimate], else 0.
  static num _known(num? actual, num? estimate) =>
      (actual != null && actual > 0) ? actual : (estimate ?? 0);

  /// The amount shown to the driver: their own share (`driverAmount`), never
  /// the rider's fare. Only on completed rides: the API sets it once the ride
  /// is done, so every other status shows no amount (null). No tip: the
  /// driver app has no tip feature (`tipForDriver` is parsed, never shown).
  num? get driverEarning =>
      tripStatus == TripStatus.completed ? driverAmount : null;

  /// The fare's ISO currency code (upper case), else the app default.
  String get currencyCode =>
      fareDetails?.currency?.toUpperCase() ?? AppConstants.currencyCode;

  /// An open dispatch offer the driver can still accept or reject.
  bool get isRequest => dispatch.driverStatus?.isOffer ?? false;

  /// [isRequest] and its offer hasn't run out (a request without an expiry,
  /// e.g. an admin assignment, stays open).
  bool get isOpenRequest =>
      isRequest && (dispatch.offerEndsAt?.isAfter(DateTime.now()) ?? true);

  /// Names this offer, not just the booking: dispatch offers a booking again
  /// in later rounds, and each round is a new offer to show. Built from
  /// server values only, so fetching the same offer again keeps the key.
  String get offerKey {
    final stamp =
        dispatch.offer?.startedAt ??
        dispatch.offer?.expiresAt ??
        dispatch.offerExpiresAt ??
        dispatch.driverStatusModifiedAt;
    return '$id#${dispatch.round}#${stamp?.millisecondsSinceEpoch ?? ''}';
  }

  /// The driver accepted this ride and can still move it on (Active Ride):
  /// scheduled, on the way, arrived or on the trip.
  bool get canProgress =>
      dispatch.driverStatus == DriverStatus.accept && status?.next != null;

  /// Shows the "Overdue" chip: overdue and still not started (a live
  /// update may have moved it on since the API said so).
  bool get showsOverdue => isOverdue && status == BookingStatus.scheduled;

  /// When the ride can be started: the API's time, else 60 minutes before
  /// pickup (a response without it, e.g. an accept answer).
  DateTime? get startAllowedAt =>
      rideStartAllowedAt ??
      scheduledAt?.subtract(AppConstants.rideStartLeadTime);

  /// Whether the driver may start the ride (Enroute) at [now]. The API's
  /// [canStartRide] dates from the list load, so the time is checked too.
  /// A ride already under way is past that step.
  bool canStartAt(DateTime now) {
    if (status != BookingStatus.scheduled || canStartRide) return true;
    final at = startAllowedAt;
    return at != null && !now.isBefore(at);
  }

  /// [canProgress] and it can be started now: Go to Ride opens Active Ride.
  bool get canGoToRide => canProgress && canStartAt(DateTime.now());

  /// The driver is on the way, waiting at the pickup or on the trip.
  bool get isInProgress =>
      dispatch.driverStatus == DriverStatus.accept &&
      (status?.isActive ?? false);

  /// Where the ride stands for this driver: their own answer first (an open
  /// offer, rejected, or given up → cancelled), else the booking's status.
  TripStatus? get tripStatus => switch (dispatch.driverStatus) {
    DriverStatus.assigned => TripStatus.request,
    DriverStatus.reject => TripStatus.rejected,
    DriverStatus.cancel => TripStatus.cancelled,
    _ => status?.tripStatus,
  };

  /// Completed, cancelled or rejected, for this driver or as a booking (an
  /// unanswered offer whose booking was cancelled too): nothing left to drive.
  bool get isOver =>
      !(tripStatus?.isUpcoming ?? true) ||
      !(status?.tripStatus.isUpcoming ?? true);

  /// This ride with [dispatch] in place of its own (e.g. after the driver
  /// accepts it).
  Ride withDispatch(RideDispatch dispatch) => _copy(dispatch: dispatch);

  /// This ride moved to [status] (when the server sends no booking back).
  Ride withStatus(BookingStatus status) => _copy(status: status);

  /// This ride (an update answer, e.g. accept) with the list-only parts it
  /// lacks taken from [listed]: driver details, payout, ratings, chat, the
  /// fare / cancellation breakdowns and the start window (`canStartRide`,
  /// `rideStartAllowedAt`), so Go to Ride is enabled right after accepting.
  Ride withListDetailsFrom(Ride listed) => _copy(
    canStartRide: canStartRide || listed.canStartRide,
    rideStartAllowedAt: rideStartAllowedAt ?? listed.rideStartAllowedAt,
    driverPaymentStatus: driverPaymentStatus ?? listed.driverPaymentStatus,
    paidOutAt: paidOutAt ?? listed.paidOutAt,
    rider: rider ?? listed.rider,
    driver: driver ?? listed.driver,
    ratingByDriver: ratingByDriver.isEmpty ? listed.ratingByDriver : null,
    ratingByUser: ratingByUser.isEmpty ? listed.ratingByUser : null,
    conversationId: conversationId ?? listed.conversationId,
    fareDetails: fareDetails ?? listed.fareDetails,
    cancellationBreakdown:
        cancellationBreakdown ?? listed.cancellationBreakdown,
  );

  Ride _copy({
    BookingStatus? status,
    RideDispatch? dispatch,
    DriverPayoutStatus? driverPaymentStatus,
    DateTime? paidOutAt,
    RideRider? rider,
    RideDriver? driver,
    Map<String, dynamic>? ratingByDriver,
    Map<String, dynamic>? ratingByUser,
    String? conversationId,
    FareDetails? fareDetails,
    CancellationBreakdown? cancellationBreakdown,
    bool? canStartRide,
    DateTime? rideStartAllowedAt,
  }) => Ride(
    id: id,
    ticketId: ticketId,
    userId: userId,
    type: type,
    status: status ?? this.status,
    note: note,
    scheduledAt: scheduledAt,
    rideStartAt: rideStartAt,
    rideEndAt: rideEndAt,
    driverArrivedAt: driverArrivedAt,
    vehicleBoarded: vehicleBoarded,
    pickup: pickup,
    pickupLocation: pickupLocation,
    dropOff: dropOff,
    dropOffLocation: dropOffLocation,
    sourceDestHistory: sourceDestHistory,
    isBookingRouteModify: isBookingRouteModify,
    isUpdated: isUpdated,
    isAirportBooking: isAirportBooking,
    isMeetAndGreetService: isMeetAndGreetService,
    hasBoosterSeat: hasBoosterSeat,
    airportTerminalDetails: airportTerminalDetails,
    flightNumber: flightNumber,
    meetAndGreetUserName: meetAndGreetUserName,
    vehicleId: vehicleId,
    vehicle: vehicle,
    fare: fare,
    payment: payment,
    cancellation: cancellation,
    dispatch: dispatch ?? this.dispatch,
    driverAmount: driverAmount,
    driverPaymentId: driverPaymentId,
    driverPaymentStatus: driverPaymentStatus ?? this.driverPaymentStatus,
    paidOutAt: paidOutAt ?? this.paidOutAt,
    driverRatingId: driverRatingId,
    userRatingId: userRatingId,
    isRatingSkippedByUser: isRatingSkippedByUser,
    isRatingSkippedByDriver: isRatingSkippedByDriver,
    isDefaultBooking: isDefaultBooking,
    isOverdue: isOverdue,
    canStartRide: canStartRide ?? this.canStartRide,
    rideStartAllowedAt: rideStartAllowedAt ?? this.rideStartAllowedAt,
    useReferralCode: useReferralCode,
    referralCode: referralCode,
    couponCode: couponCode,
    couponId: couponId,
    couponDetails: couponDetails,
    rider: rider ?? this.rider,
    driver: driver ?? this.driver,
    ratingByDriver: ratingByDriver ?? this.ratingByDriver,
    ratingByUser: ratingByUser ?? this.ratingByUser,
    conversationId: conversationId ?? this.conversationId,
    fareDetails: fareDetails ?? this.fareDetails,
    cancellationBreakdown: cancellationBreakdown ?? this.cancellationBreakdown,
    createdAt: createdAt,
    insertedAt: insertedAt,
    updatedAt: updatedAt,
  );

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
    isOverdue,
    canStartRide,
    rideStartAllowedAt,
    useReferralCode,
    referralCode,
    couponCode,
    couponId,
    couponDetails,
    rider,
    driver,
    ratingByDriver,
    ratingByUser,
    conversationId,
    fareDetails,
    cancellationBreakdown,
    createdAt,
    insertedAt,
    updatedAt,
  ];
}
