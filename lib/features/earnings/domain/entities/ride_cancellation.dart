import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A ride's cancellation and refund; empty values on a ride that wasn't
/// cancelled.
@immutable
class RideCancellation extends Equatable {
  const RideCancellation({
    this.cancelledAt,
    this.cancelledById,
    this.reason,
    this.refundStatus,
    this.refundPercentage,
    this.refundAmount,
    this.chargesPercentage,
    this.charges,
  });

  /// `cancellationTime`.
  final DateTime? cancelledAt;
  final String? cancelledById;

  /// `cancellationReason`.
  final String? reason;

  /// Null when unknown.
  final RefundStatus? refundStatus;
  final num? refundPercentage;
  final num? refundAmount;

  /// `cancellationChargesPercentage` and `cancellationCharges`.
  final num? chargesPercentage;
  final num? charges;

  @override
  List<Object?> get props => [
    cancelledAt,
    cancelledById,
    reason,
    refundStatus,
    refundPercentage,
    refundAmount,
    chargesPercentage,
    charges,
  ];
}
