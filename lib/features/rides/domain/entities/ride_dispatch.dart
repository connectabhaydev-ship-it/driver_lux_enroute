import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'ride_offer.dart';

/// Finding and assigning a ride's driver: auto-dispatch rounds and the
/// driver's answer.
@immutable
class RideDispatch extends Equatable {
  const RideDispatch({
    this.driverId,
    this.isDriverAllocated = false,
    this.driverAllocatedAt,
    this.driverStatus,
    this.driverStatusModifiedAt,
    this.isReassignDriver = false,
    this.dispatchStatus,
    this.offer,
    this.offerExpiresAt,
    this.offeredDriverIds = const [],
    this.rejectedDriverIds = const [],
    this.round = 0,
    this.nextRoundAt,
    this.releaseHistory = const [],
  });

  final String? driverId;
  final bool isDriverAllocated;
  final DateTime? driverAllocatedAt;

  /// Null when the server sent an unknown value.
  final DriverStatus? driverStatus;

  /// `driverStatusModifiedOn`.
  final DateTime? driverStatusModifiedAt;
  final bool isReassignDriver;

  /// Null when the server sent an unknown value.
  final DispatchStatus? dispatchStatus;

  /// Timing of the open offer; null when `isOffer` is false or not sent (an
  /// admin assignment, an answered ride).
  final RideOffer? offer;

  /// `dispatchOfferExpiresAt`, `dispatchOfferedDriverIds`,
  /// `dispatchRejectedDriverIds`, `dispatchRound`, `dispatchNextRoundAt`.
  final DateTime? offerExpiresAt;
  final List<String> offeredDriverIds;
  final List<String> rejectedDriverIds;
  final int round;
  final DateTime? nextRoundAt;

  /// `driverReleaseHistory`: drivers who gave the ride back. Raw maps (no
  /// example of an entry yet).
  final List<Map<String, dynamic>> releaseHistory;

  /// When the offer ends on this phone: [offer]'s end, else the server's
  /// [offerExpiresAt]; null when it doesn't expire.
  DateTime? get offerEndsAt => offer?.endsAt ?? offerExpiresAt;

  /// This dispatch with the driver's answer set to [status].
  RideDispatch withDriverStatus(DriverStatus status) => RideDispatch(
    driverId: driverId,
    isDriverAllocated: isDriverAllocated,
    driverAllocatedAt: driverAllocatedAt,
    driverStatus: status,
    driverStatusModifiedAt: driverStatusModifiedAt,
    isReassignDriver: isReassignDriver,
    dispatchStatus: dispatchStatus,
    offer: offer,
    offerExpiresAt: offerExpiresAt,
    offeredDriverIds: offeredDriverIds,
    rejectedDriverIds: rejectedDriverIds,
    round: round,
    nextRoundAt: nextRoundAt,
    releaseHistory: releaseHistory,
  );

  @override
  List<Object?> get props => [
    driverId,
    isDriverAllocated,
    driverAllocatedAt,
    driverStatus,
    driverStatusModifiedAt,
    isReassignDriver,
    dispatchStatus,
    offer,
    offerExpiresAt,
    offeredDriverIds,
    rejectedDriverIds,
    round,
    nextRoundAt,
    releaseHistory,
  ];
}
