import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// One week from the weekly summary (`driverWeeklyPaymentList[]`): its id,
/// the driver's totals and the payout.
@immutable
class EarningsWeek extends Equatable {
  const EarningsWeek({
    required this.weekString,
    this.startsOn,
    this.endsOn,
    this.totalAmount,
    this.paidAmount,
    this.pendingAmount,
    this.totalBookings,
    this.transferredAt,
    this.status,
  });

  /// The week's id (`Sep 28 2026 to Oct 04 2026`); passed to the weekly
  /// details call.
  final String weekString;

  /// The week's first and last day, read from [weekString]; null when it
  /// isn't in the expected format.
  final DateTime? startsOn;
  final DateTime? endsOn;

  /// What the driver earned in the week, how much of it is paid out and how
  /// much is still pending.
  final num? totalAmount;
  final num? paidAmount;
  final num? pendingAmount;

  /// Rides in the week.
  final int? totalBookings;

  /// `transferDate`: when the payout was sent; null until paid.
  final DateTime? transferredAt;
  final DriverPayoutStatus? status;

  @override
  List<Object?> get props => [
    weekString,
    startsOn,
    endsOn,
    totalAmount,
    paidAmount,
    pendingAmount,
    totalBookings,
    transferredAt,
    status,
  ];
}
