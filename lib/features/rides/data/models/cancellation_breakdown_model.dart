import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/cancellation_breakdown.dart';

/// `cancellationBreakdown` of a cancelled booking (also the ride cache).
@immutable
class CancellationBreakdownModel extends CancellationBreakdown {
  const CancellationBreakdownModel({
    required super.amount,
    super.label,
    super.percentage,
    super.bookingAmount,
    super.refundAmount,
    super.refundPercentage,
    super.cancelledBy,
    super.cancelledAt,
    super.reason,
  });

  /// Null when missing or without an `amount`.
  static CancellationBreakdownModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final amount = JsonUtils.toNum(json?['amount']);
    if (json == null || amount == null) return null;
    return CancellationBreakdownModel(
      amount: amount,
      label: JsonUtils.toText(json['label']),
      percentage: JsonUtils.toNum(json['percentage']),
      bookingAmount: JsonUtils.toNum(json['bookingAmount']),
      refundAmount: JsonUtils.toNum(json['refundAmount']),
      refundPercentage: JsonUtils.toNum(json['refundPercentage']),
      cancelledBy: CancelledBy.fromApi(json['cancelledBy'] as String?),
      cancelledAt: JsonUtils.fromEpochSeconds(json['cancelledAt']),
      reason: JsonUtils.toText(json['reason']),
    );
  }

  factory CancellationBreakdownModel.fromEntity(CancellationBreakdown e) =>
      CancellationBreakdownModel(
        amount: e.amount,
        label: e.label,
        percentage: e.percentage,
        bookingAmount: e.bookingAmount,
        refundAmount: e.refundAmount,
        refundPercentage: e.refundPercentage,
        cancelledBy: e.cancelledBy,
        cancelledAt: e.cancelledAt,
        reason: e.reason,
      );

  /// Same shape as the API (`cancelledAt` in epoch seconds).
  Map<String, dynamic> toJson() => {
    'label': label,
    'amount': amount,
    'percentage': percentage,
    'bookingAmount': bookingAmount,
    'refundAmount': refundAmount,
    'refundPercentage': refundPercentage,
    'cancelledBy': cancelledBy?.name,
    'cancelledAt': JsonUtils.toEpochSecondsOrNull(cancelledAt),
    'reason': reason,
  };
}
