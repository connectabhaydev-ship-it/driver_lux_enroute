import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/earnings_week_details.dart';
import 'earnings_ride_model.dart';

/// Weekly details `data` (`{ totalDriverAmount, bookingList[] }`) for
/// [weekString], also the cache shape.
@immutable
class EarningsWeekDetailsModel extends EarningsWeekDetails {
  const EarningsWeekDetailsModel({
    required super.weekString,
    super.totalDriverAmount,
    super.rides,
  });

  factory EarningsWeekDetailsModel.fromJson(
    Map<String, dynamic> json, {
    required String weekString,
  }) => EarningsWeekDetailsModel(
    weekString: weekString,
    totalDriverAmount: JsonUtils.toNum(json['totalDriverAmount']),
    rides: EarningsRideModel.listFromJson(json['bookingList']),
  );

  factory EarningsWeekDetailsModel.fromEntity(EarningsWeekDetails e) =>
      EarningsWeekDetailsModel(
        weekString: e.weekString,
        totalDriverAmount: e.totalDriverAmount,
        rides: e.rides,
      );

  /// Cache only: reads back with [fromJson] and `weekString`.
  Map<String, dynamic> toJson() => {
    'weekString': weekString,
    'totalDriverAmount': totalDriverAmount,
    'bookingList': [
      for (final ride in rides) EarningsRideModel.fromEntity(ride).toJson(),
    ],
  };
}
