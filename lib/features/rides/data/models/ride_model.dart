import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_cancellation.dart';
import '../../domain/entities/ride_dispatch.dart';
import '../../domain/entities/ride_driver.dart';
import '../../domain/entities/ride_fare.dart';
import '../../domain/entities/ride_offer.dart';
import '../../domain/entities/ride_payment.dart';
import '../../domain/entities/ride_rider.dart';
import 'cancellation_breakdown_model.dart';
import 'fare_breakdown_item_model.dart';
import 'fare_details_model.dart';
import 'ride_vehicle_model.dart';

/// A booking of `bookingList` (booking list, weekly details), also the cache shape (same
/// keys). Not read: `_id` (same as `bookingId`), `sourceLocationPoint` /
/// `destLocationPoint` (GeoJSON copies of the locations) and Mongo's `__v`.
@immutable
class RideModel extends Ride {
  const RideModel({
    required super.id,
    super.ticketId,
    super.userId,
    super.type,
    super.status,
    super.note,
    super.scheduledAt,
    super.rideStartAt,
    super.rideEndAt,
    super.driverArrivedAt,
    super.vehicleBoarded,
    super.pickup,
    super.pickupLocation,
    super.dropOff,
    super.dropOffLocation,
    super.sourceDestHistory,
    super.isBookingRouteModify,
    super.isUpdated,
    super.isAirportBooking,
    super.isMeetAndGreetService,
    super.hasBoosterSeat,
    super.airportTerminalDetails,
    super.flightNumber,
    super.meetAndGreetUserName,
    super.vehicleId,
    super.vehicle,
    super.fare,
    super.payment,
    super.cancellation,
    super.dispatch,
    super.driverAmount,
    super.driverPaymentId,
    super.driverPaymentStatus,
    super.paidOutAt,
    super.driverRatingId,
    super.userRatingId,
    super.isRatingSkippedByUser,
    super.isRatingSkippedByDriver,
    super.isDefaultBooking,
    super.isOverdue,
    super.canStartRide,
    super.rideStartAllowedAt,
    super.useReferralCode,
    super.referralCode,
    super.couponCode,
    super.couponId,
    super.couponDetails,
    super.rider,
    super.driver,
    super.ratingByDriver,
    super.ratingByUser,
    super.conversationId,
    super.fareDetails,
    super.cancellationBreakdown,
    super.createdAt,
    super.insertedAt,
    super.updatedAt,
  });

  /// Null without an id (no stable key for its card).
  static RideModel? fromJson(Map<String, dynamic> json) {
    final id =
        JsonUtils.toText(json['bookingId']) ?? JsonUtils.toText(json['_id']);
    if (id == null) return null;
    return RideModel(
      id: id,
      ticketId: JsonUtils.toText(json['ticketId']),
      userId: JsonUtils.toText(json['userId']),
      type: BookingType.fromApi(json['type'] as String?),
      status: BookingStatus.fromApi(json['status'] as String?),
      note: JsonUtils.toText(json['note']),
      scheduledAt: JsonUtils.fromEpochSeconds(json['scheduledEpoch']),
      rideStartAt: JsonUtils.fromEpochSeconds(json['rideStartEpoch']),
      rideEndAt: JsonUtils.fromEpochSeconds(json['rideEndEpoch']),
      driverArrivedAt: JsonUtils.fromEpochSeconds(json['driverArrivedAt']),
      vehicleBoarded: JsonUtils.toBool(json['vehicleBoarded']),
      pickup: JsonUtils.toText(json['sourceName']),
      pickupLocation: GeoPoint.fromLatLng(json['sourceLocation']),
      dropOff: JsonUtils.toText(json['destName']),
      dropOffLocation: GeoPoint.fromLatLng(json['destLocation']),
      sourceDestHistory: JsonUtils.toMapList(json['sourceDestHistory']),
      isBookingRouteModify: JsonUtils.toBool(json['isBookingRouteModify']),
      isUpdated: JsonUtils.toBool(json['isUpdated']),
      isAirportBooking: JsonUtils.toBool(json['isAirportBooking']),
      isMeetAndGreetService: JsonUtils.toBool(json['isMeetAndGreetService']),
      hasBoosterSeat: JsonUtils.toBool(json['hasBoosterSeat']),
      airportTerminalDetails: JsonUtils.toText(json['airportTerminalDetails']),
      flightNumber: JsonUtils.toText(json['flightNumber']),
      meetAndGreetUserName: JsonUtils.toText(json['meetAndGreetUserName']),
      vehicleId: JsonUtils.toText(json['vehicleId']),
      vehicle: RideVehicleModel.fromJson(json['vehicleDetails']),
      fare: _fare(json),
      payment: _payment(json),
      cancellation: _cancellation(json),
      dispatch: _dispatch(json),
      driverAmount: JsonUtils.toNum(json['driverAmount']),
      driverPaymentId: JsonUtils.toText(json['driverPaymentId']),
      driverPaymentStatus: DriverPayoutStatus.fromApi(
        json['driverPaymentStatus'] as String?,
      ),
      paidOutAt: JsonUtils.fromEpochSeconds(json['driverPaymentTransferDate']),
      driverRatingId: JsonUtils.toText(json['driverRatingId']),
      userRatingId: JsonUtils.toText(json['userRatingId']),
      isRatingSkippedByUser: JsonUtils.toBool(json['isRatingSkippedByUser']),
      isRatingSkippedByDriver: JsonUtils.toBool(
        json['isRatingSkippedByDriver'],
      ),
      isDefaultBooking: JsonUtils.toBool(json['isDefaultBooking']),
      isOverdue: JsonUtils.toBool(json['isOverdue']),
      canStartRide: JsonUtils.toBool(json['canStartRide']),
      rideStartAllowedAt: JsonUtils.fromEpochSeconds(
        json['rideStartAllowedAt'],
      ),
      useReferralCode: JsonUtils.toBool(json['useReferralCode']),
      referralCode: JsonUtils.toText(json['referralCode']),
      couponCode: JsonUtils.toText(json['couponCode']),
      couponId: JsonUtils.toText(json['couponId']),
      couponDetails: JsonUtils.toMap(json['couponDetails']) ?? const {},
      createdAt: JsonUtils.toDate(json['creationDate']),
      rider: _rider(JsonUtils.toMap(json['userDetails'])),
      driver: _driver(JsonUtils.toMap(json['driverDetails'])),
      ratingByDriver: JsonUtils.toMap(json['ratingByDriver']) ?? const {},
      ratingByUser: JsonUtils.toMap(json['ratingByUser']) ?? const {},
      conversationId: JsonUtils.toText(json['conversationId']),
      fareDetails: FareDetailsModel.fromJson(json['fareBreakdown']),
      cancellationBreakdown: CancellationBreakdownModel.fromJson(
        json['cancellationBreakdown'],
      ),
      insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
      updatedAt: JsonUtils.toDate(json['updatedAt']),
    );
  }

  static List<RideModel> listFromJson(Object? json) => [
    for (final item in JsonUtils.toMapList(json)) ?fromJson(item),
  ];

  factory RideModel.fromEntity(Ride e) => RideModel(
    id: e.id,
    ticketId: e.ticketId,
    userId: e.userId,
    type: e.type,
    status: e.status,
    note: e.note,
    scheduledAt: e.scheduledAt,
    rideStartAt: e.rideStartAt,
    rideEndAt: e.rideEndAt,
    driverArrivedAt: e.driverArrivedAt,
    vehicleBoarded: e.vehicleBoarded,
    pickup: e.pickup,
    pickupLocation: e.pickupLocation,
    dropOff: e.dropOff,
    dropOffLocation: e.dropOffLocation,
    sourceDestHistory: e.sourceDestHistory,
    isBookingRouteModify: e.isBookingRouteModify,
    isUpdated: e.isUpdated,
    isAirportBooking: e.isAirportBooking,
    isMeetAndGreetService: e.isMeetAndGreetService,
    hasBoosterSeat: e.hasBoosterSeat,
    airportTerminalDetails: e.airportTerminalDetails,
    flightNumber: e.flightNumber,
    meetAndGreetUserName: e.meetAndGreetUserName,
    vehicleId: e.vehicleId,
    vehicle: e.vehicle,
    fare: e.fare,
    payment: e.payment,
    cancellation: e.cancellation,
    dispatch: e.dispatch,
    driverAmount: e.driverAmount,
    driverPaymentId: e.driverPaymentId,
    driverPaymentStatus: e.driverPaymentStatus,
    paidOutAt: e.paidOutAt,
    driverRatingId: e.driverRatingId,
    userRatingId: e.userRatingId,
    isRatingSkippedByUser: e.isRatingSkippedByUser,
    isRatingSkippedByDriver: e.isRatingSkippedByDriver,
    isDefaultBooking: e.isDefaultBooking,
    isOverdue: e.isOverdue,
    canStartRide: e.canStartRide,
    rideStartAllowedAt: e.rideStartAllowedAt,
    useReferralCode: e.useReferralCode,
    referralCode: e.referralCode,
    couponCode: e.couponCode,
    couponId: e.couponId,
    couponDetails: e.couponDetails,
    rider: e.rider,
    driver: e.driver,
    ratingByDriver: e.ratingByDriver,
    ratingByUser: e.ratingByUser,
    conversationId: e.conversationId,
    fareDetails: e.fareDetails,
    cancellationBreakdown: e.cancellationBreakdown,
    createdAt: e.createdAt,
    insertedAt: e.insertedAt,
    updatedAt: e.updatedAt,
  );

  /// Same keys as [fromJson] (HydratedBloc cache).
  Map<String, dynamic> toJson() => {
    'bookingId': id,
    'ticketId': ticketId,
    'userId': userId,
    'type': type?.apiKey,
    'status': status?.name,
    'note': note,
    'scheduledEpoch': JsonUtils.toEpochSecondsOrNull(scheduledAt),
    'rideStartEpoch': JsonUtils.toEpochSecondsOrNull(rideStartAt),
    'rideEndEpoch': JsonUtils.toEpochSecondsOrNull(rideEndAt),
    'driverArrivedAt': JsonUtils.toEpochSecondsOrNull(driverArrivedAt),
    'vehicleBoarded': vehicleBoarded,
    'sourceName': pickup,
    'sourceLocation': pickupLocation?.toLatLng(),
    'destName': dropOff,
    'destLocation': dropOffLocation?.toLatLng(),
    'sourceDestHistory': sourceDestHistory,
    'isBookingRouteModify': isBookingRouteModify,
    'isUpdated': isUpdated,
    'isAirportBooking': isAirportBooking,
    'isMeetAndGreetService': isMeetAndGreetService,
    'hasBoosterSeat': hasBoosterSeat,
    'airportTerminalDetails': airportTerminalDetails,
    'flightNumber': flightNumber,
    'meetAndGreetUserName': meetAndGreetUserName,
    'vehicleId': vehicleId,
    'vehicleDetails': vehicle == null
        ? null
        : RideVehicleModel.fromEntity(vehicle!).toJson(),
    ..._fareJson(fare),
    ..._paymentJson(payment),
    ..._cancellationJson(cancellation),
    ..._dispatchJson(dispatch),
    'driverAmount': driverAmount,
    'driverPaymentId': driverPaymentId,
    'driverPaymentStatus': driverPaymentStatus?.name,
    'driverPaymentTransferDate': JsonUtils.toEpochSecondsOrNull(paidOutAt),
    'driverRatingId': driverRatingId,
    'userRatingId': userRatingId,
    'isRatingSkippedByUser': isRatingSkippedByUser,
    'isRatingSkippedByDriver': isRatingSkippedByDriver,
    'isDefaultBooking': isDefaultBooking,
    'isOverdue': isOverdue,
    'canStartRide': canStartRide,
    'rideStartAllowedAt': JsonUtils.toEpochSecondsOrNull(rideStartAllowedAt),
    'useReferralCode': useReferralCode,
    'referralCode': referralCode,
    'couponCode': couponCode,
    'couponId': couponId,
    'couponDetails': couponDetails,
    'userDetails': _riderJson(rider),
    'driverDetails': _driverJson(driver),
    'ratingByDriver': ratingByDriver,
    'ratingByUser': ratingByUser,
    'conversationId': conversationId,
    'fareBreakdown': switch (fareDetails) {
      final f? => FareDetailsModel.fromEntity(f).toJson(),
      null => null,
    },
    'cancellationBreakdown': switch (cancellationBreakdown) {
      final c? => CancellationBreakdownModel.fromEntity(c).toJson(),
      null => null,
    },
    'creationDate': JsonUtils.toIsoOrNull(createdAt),
    'insertDate': JsonUtils.toEpochSecondsOrNull(insertedAt),
    'updatedAt': JsonUtils.toIsoOrNull(updatedAt),
  };

  static RideFare _fare(Map<String, dynamic> json) => RideFare(
    estimatedAmount: JsonUtils.toNum(json['estimatedAmount']),
    estimatedTimeTakenSecs: JsonUtils.toNum(json['estimatedTimeTaken']),
    estimatedMilesCovered: JsonUtils.toNum(json['estimatedMilesCovered']),
    estimatedBreakdown: FareBreakdownItemModel.listFromJson(
      json['estimatedAmountBreakdown'],
    ),
    payableAmount: JsonUtils.toNum(json['payableAmount']),
    totalPayableAmount: JsonUtils.toNum(json['totalPayableAmount']),
    payableBreakdown: FareBreakdownItemModel.listFromJson(
      json['payableAmountBreakdown'],
    ),
    timeTakenSecs: JsonUtils.toNum(json['timeTaken']),
    milesCovered: JsonUtils.toNum(json['milesCovered']),
    bookedHours: JsonUtils.toNum(json['bookedHours']),
    extendedHoursHistory: JsonUtils.toMapList(json['extendedHoursHistory']),
    meetAndGreetCharges: JsonUtils.toNum(json['meetAndGreetCharges']),
    waitingCharges: JsonUtils.toNum(json['waitingCharges']),
    payableSecondsWaited: JsonUtils.toNum(json['payableSecondsWaited']),
    freeWaitingMins: JsonUtils.toNum(json['freeWaitingMins']),
    waitingTimeStartAt: JsonUtils.fromEpochSeconds(json['waitingTimeStartAt']),
    waitingStartFcmSent: JsonUtils.toBool(json['waitingStartFcmSent']),
    tipForDriver: JsonUtils.toNum(json['tipForDriver']),
    isTipIncluded: JsonUtils.toBool(json['isTipIncluded']),
    amountDue: JsonUtils.toNum(json['amountDue']),
  );

  static Map<String, dynamic> _fareJson(RideFare f) => {
    'estimatedAmount': f.estimatedAmount,
    'estimatedTimeTaken': f.estimatedTimeTakenSecs,
    'estimatedMilesCovered': f.estimatedMilesCovered,
    'estimatedAmountBreakdown': FareBreakdownItemModel.listToJson(
      f.estimatedBreakdown,
    ),
    'payableAmount': f.payableAmount,
    'totalPayableAmount': f.totalPayableAmount,
    'payableAmountBreakdown': FareBreakdownItemModel.listToJson(
      f.payableBreakdown,
    ),
    'timeTaken': f.timeTakenSecs,
    'milesCovered': f.milesCovered,
    'bookedHours': f.bookedHours,
    'extendedHoursHistory': f.extendedHoursHistory,
    'meetAndGreetCharges': f.meetAndGreetCharges,
    'waitingCharges': f.waitingCharges,
    'payableSecondsWaited': f.payableSecondsWaited,
    'freeWaitingMins': f.freeWaitingMins,
    'waitingTimeStartAt': JsonUtils.toEpochSecondsOrNull(f.waitingTimeStartAt),
    'waitingStartFcmSent': f.waitingStartFcmSent,
    'tipForDriver': f.tipForDriver,
    'isTipIncluded': f.isTipIncluded,
    'amountDue': f.amountDue,
  };

  static RidePayment _payment(Map<String, dynamic> json) {
    final scheme = JsonUtils.toText(json['cardScheme']);
    return RidePayment(
      cardId: JsonUtils.toText(json['cardId']),
      maskedCard: JsonUtils.toText(json['maskedCard']),
      cardScheme: scheme == null ? null : CardScheme.fromName(scheme),
      nameOnCard: JsonUtils.toText(json['nameOnCard']),
      expiryMonth: JsonUtils.toInt(json['expiryMonth']),
      expiryYear: JsonUtils.toInt(json['expiryYear']),
      paymentMethodId: JsonUtils.toText(json['paymentMethodId']),
      servicePaymentId: JsonUtils.toText(json['servicePaymentId']),
      stripeId: JsonUtils.toText(json['stripeId']),
      paymentStatus: PaymentStatus.fromApi(json['paymentStatus'] as String?),
      initialCaptureSuccess: JsonUtils.toBool(json['initialCaptureSuccess']),
      transactionStatus: TransactionStatus.fromApi(
        json['transactionStatus'] as String?,
      ),
      transactionStatusForTip: TipStatus.fromApi(
        json['transactionStatusForTip'] as String?,
      ),
    );
  }

  static Map<String, dynamic> _paymentJson(RidePayment p) => {
    'cardId': p.cardId,
    'maskedCard': p.maskedCard,
    'cardScheme': p.cardScheme?.apiValue,
    'nameOnCard': p.nameOnCard,
    'expiryMonth': p.expiryMonth,
    'expiryYear': p.expiryYear,
    'paymentMethodId': p.paymentMethodId,
    'servicePaymentId': p.servicePaymentId,
    'stripeId': p.stripeId,
    'paymentStatus': p.paymentStatus?.apiKey,
    'initialCaptureSuccess': p.initialCaptureSuccess,
    'transactionStatus': p.transactionStatus?.name,
    'transactionStatusForTip': p.transactionStatusForTip?.name,
  };

  static RideCancellation _cancellation(Map<String, dynamic> json) =>
      RideCancellation(
        cancelledAt: JsonUtils.fromEpochSeconds(json['cancellationTime']),
        cancelledBy: CancelledBy.fromApi(json['cancelledBy'] as String?),
        cancelledById: JsonUtils.toText(json['cancelledById']),
        cancelledByName: JsonUtils.toText(json['cancelledByName']),
        reason: JsonUtils.toText(json['cancellationReason']),
        refundStatus: RefundStatus.fromApi(json['refundStatus'] as String?),
        refundPercentage: JsonUtils.toNum(json['refundPercentage']),
        refundAmount: JsonUtils.toNum(json['refundAmount']),
        chargesPercentage: JsonUtils.toNum(
          json['cancellationChargesPercentage'],
        ),
        charges: JsonUtils.toNum(json['cancellationCharges']),
      );

  static Map<String, dynamic> _cancellationJson(RideCancellation c) => {
    'cancellationTime': JsonUtils.toEpochSecondsOrNull(c.cancelledAt),
    'cancelledBy': c.cancelledBy?.name,
    'cancelledById': c.cancelledById,
    'cancelledByName': c.cancelledByName,
    'cancellationReason': c.reason,
    'refundStatus': c.refundStatus?.apiKey,
    'refundPercentage': c.refundPercentage,
    'refundAmount': c.refundAmount,
    'cancellationChargesPercentage': c.chargesPercentage,
    'cancellationCharges': c.charges,
  };

  static RideDispatch _dispatch(Map<String, dynamic> json) => RideDispatch(
    driverId: JsonUtils.toText(json['driverId']),
    isDriverAllocated: JsonUtils.toBool(json['isDriverAllocated']),
    driverAllocatedAt: JsonUtils.fromEpochSeconds(json['driverAllocatedAt']),
    driverStatus: DriverStatus.fromApi(json['driverStatus'] as String?),
    driverStatusModifiedAt: JsonUtils.fromEpochSeconds(
      json['driverStatusModifiedOn'],
    ),
    isReassignDriver: JsonUtils.toBool(json['isReassignDriver']),
    dispatchStatus: DispatchStatus.fromApi(json['dispatchStatus'] as String?),
    offer: _offer(json),
    offerExpiresAt: JsonUtils.fromEpochSeconds(json['dispatchOfferExpiresAt']),
    offeredDriverIds: JsonUtils.toStringList(json['dispatchOfferedDriverIds']),
    rejectedDriverIds: JsonUtils.toStringList(
      json['dispatchRejectedDriverIds'],
    ),
    round: JsonUtils.toInt(json['dispatchRound']) ?? 0,
    nextRoundAt: JsonUtils.fromEpochSeconds(json['dispatchNextRoundAt']),
    releaseHistory: JsonUtils.toMapList(json['driverReleaseHistory']),
  );

  /// Null unless `isOffer`. The end is counted from now with the server's
  /// remaining seconds; a cached ride keeps the end it was saved with
  /// ([_offerEndsAtKey]), so reopening the app doesn't restart the countdown.
  static RideOffer? _offer(Map<String, dynamic> json) {
    if (!JsonUtils.toBool(json['isOffer'])) return null;
    final remaining = JsonUtils.toInt(json['offerRemainingSeconds']) ?? 0;
    return RideOffer(
      endsAt:
          JsonUtils.fromEpochMillis(json[_offerEndsAtKey]) ??
          DateTime.fromMillisecondsSinceEpoch(
            DateTime.now().millisecondsSinceEpoch +
                remaining * Duration.millisecondsPerSecond,
          ),
      startedAt: JsonUtils.fromEpochSeconds(json['offerStartedAt']),
      expiresAt: JsonUtils.fromEpochSeconds(json['offerExpiresAt']),
      durationSeconds: JsonUtils.toInt(json['offerDurationSeconds']) ?? 0,
      remainingSeconds: remaining,
    );
  }

  static Map<String, dynamic> _offerJson(RideOffer? o) => {
    'isOffer': o != null,
    if (o != null) ...{
      'offerStartedAt': JsonUtils.toEpochSecondsOrNull(o.startedAt),
      'offerExpiresAt': JsonUtils.toEpochSecondsOrNull(o.expiresAt),
      'offerDurationSeconds': o.durationSeconds,
      'offerRemainingSeconds': o.remainingSeconds,
      _offerEndsAtKey: o.endsAt.millisecondsSinceEpoch,
    },
  };

  /// Cache only, never sent by the API: [RideOffer.endsAt] in epoch millis.
  static const String _offerEndsAtKey = 'localOfferEndsAt';

  static Map<String, dynamic> _dispatchJson(RideDispatch d) => {
    'driverId': d.driverId,
    'isDriverAllocated': d.isDriverAllocated,
    'driverAllocatedAt': JsonUtils.toEpochSecondsOrNull(d.driverAllocatedAt),
    'driverStatus': d.driverStatus?.name,
    'driverStatusModifiedOn': JsonUtils.toEpochSecondsOrNull(
      d.driverStatusModifiedAt,
    ),
    'isReassignDriver': d.isReassignDriver,
    'dispatchStatus': d.dispatchStatus?.name,
    ..._offerJson(d.offer),
    'dispatchOfferExpiresAt': JsonUtils.toEpochSecondsOrNull(d.offerExpiresAt),
    'dispatchOfferedDriverIds': d.offeredDriverIds,
    'dispatchRejectedDriverIds': d.rejectedDriverIds,
    'dispatchRound': d.round,
    'dispatchNextRoundAt': JsonUtils.toEpochSecondsOrNull(d.nextRoundAt),
    'driverReleaseHistory': d.releaseHistory,
  };

  static RideRider? _rider(Map<String, dynamic>? json) => json == null
      ? null
      : RideRider(
          id: JsonUtils.toText(json['userId']) ?? JsonUtils.toText(json['_id']),
          firstName: JsonUtils.toText(json['firstName']),
          mobile: JsonUtils.toText(json['mobile']),
          email: JsonUtils.toText(json['email']),
          profilePicUrl: JsonUtils.toText(json['profilePic']),
          avgRating: JsonUtils.toNum(json['avgRating']),
        );

  static Map<String, dynamic>? _riderJson(RideRider? r) => r == null
      ? null
      : {
          'userId': r.id,
          'firstName': r.firstName,
          'mobile': r.mobile,
          'email': r.email,
          'profilePic': r.profilePicUrl,
          'avgRating': r.avgRating,
        };

  static RideDriver? _driver(Map<String, dynamic>? json) => json == null
      ? null
      : RideDriver(
          id:
              JsonUtils.toText(json['driverId']) ??
              JsonUtils.toText(json['_id']),
          fullName: JsonUtils.toText(json['fullName']),
          mobile: JsonUtils.toText(json['mobile']),
          email: JsonUtils.toText(json['email']),
          profilePicUrl: JsonUtils.toText(json['profilePic']),
          vehicleRegistrationNumber: JsonUtils.toText(
            json['vehicleRegistrationNumber'],
          ),
          vehiclePlateNumber: JsonUtils.toText(json['vehiclePlateNumber']),
          vehicleMakerType: JsonUtils.toText(json['vehicleMakerType']),
          currentLocation: GeoPoint.fromLatLng(json['currentLocation']),
          currentLocationUpdatedAt: JsonUtils.fromEpochSeconds(
            json['currentLocationUpdatedAt'],
          ),
          avgRating: JsonUtils.toNum(json['avgRating']),
        );

  static Map<String, dynamic>? _driverJson(RideDriver? d) => d == null
      ? null
      : {
          'driverId': d.id,
          'fullName': d.fullName,
          'mobile': d.mobile,
          'email': d.email,
          'profilePic': d.profilePicUrl,
          'vehicleRegistrationNumber': d.vehicleRegistrationNumber,
          'vehiclePlateNumber': d.vehiclePlateNumber,
          'vehicleMakerType': d.vehicleMakerType,
          'currentLocation': d.currentLocation?.toLatLng(),
          'currentLocationUpdatedAt': JsonUtils.toEpochSecondsOrNull(
            d.currentLocationUpdatedAt,
          ),
          'avgRating': d.avgRating,
        };
}
