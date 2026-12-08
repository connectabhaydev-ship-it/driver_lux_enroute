import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// One line of a ride's fare breakdown (`payableAmountBreakdown[]`,
/// `estimatedAmountBreakdown[]`).
@immutable
class FareBreakdownItem extends Equatable {
  const FareBreakdownItem({
    required this.amount,
    this.type,
    this.isCalculated = false,
    this.timeTakenMins,
    this.milesCovered,
  });

  /// Null when the server sent an unknown type.
  final FareComponentType? type;

  /// Negative for discounts.
  final num amount;

  /// Whether [amount] is added to the total (a minimum-fare line is `false`
  /// when the metered fare is used instead, and vice versa).
  final bool isCalculated;

  /// Trip time and distance the line was priced on (distance lines only).
  final num? timeTakenMins;
  final num? milesCovered;

  @override
  List<Object?> get props => [
    type,
    amount,
    isCalculated,
    timeTakenMins,
    milesCovered,
  ];
}
