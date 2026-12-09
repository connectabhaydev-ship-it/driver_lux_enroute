import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A cancelled booking's fee bill (`cancellationBreakdown`; null on other
/// bookings): [amount] charged + [refundAmount] returned = [bookingAmount],
/// and [percentage] + [refundPercentage] = 100. A free cancellation has
/// [amount] 0. Always right, unlike the booking's own refund fields on
/// older bookings.
@immutable
class CancellationBreakdown extends Equatable {
  const CancellationBreakdown({
    required this.amount,
    this.label,
    this.percentage,
    this.bookingAmount,
    this.refundAmount,
    this.refundPercentage,
    this.cancelledBy,
    this.cancelledAt,
    this.reason,
  });

  /// Ready-to-show text ("Cancellation charge (50% of $400)").
  final String? label;

  /// The fee charged.
  final num amount;

  /// The fee's share of [bookingAmount] (right for hourly bookings too).
  final num? percentage;
  final num? bookingAmount;
  final num? refundAmount;

  /// The refund's share of [bookingAmount].
  final num? refundPercentage;
  final CancelledBy? cancelledBy;
  final DateTime? cancelledAt;
  final String? reason;

  bool get isCharged => amount > 0;

  @override
  List<Object?> get props => [
    label,
    amount,
    percentage,
    bookingAmount,
    refundAmount,
    refundPercentage,
    cancelledBy,
    cancelledAt,
    reason,
  ];
}
