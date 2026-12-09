import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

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
    this.offerExpiresAt,
    this.offeredDriverIds = const [],
    this.rejectedDriverIds = const [],
    this.round = 0,
    this.nextRoundAt,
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

  /// `dispatchOfferExpiresAt`, `dispatchOfferedDriverIds`,
  /// `dispatchRejectedDriverIds`, `dispatchRound`, `dispatchNextRoundAt`.
  final DateTime? offerExpiresAt;
  final List<String> offeredDriverIds;
  final List<String> rejectedDriverIds;
  final int round;
  final DateTime? nextRoundAt;

  @override
  List<Object?> get props => [
    driverId,
    isDriverAllocated,
    driverAllocatedAt,
    driverStatus,
    driverStatusModifiedAt,
    isReassignDriver,
    dispatchStatus,
    offerExpiresAt,
    offeredDriverIds,
    rejectedDriverIds,
    round,
    nextRoundAt,
  ];
}
