import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/earnings_week.dart';

/// An item of `driverWeeklyPaymentList` (weekly summary), also the cache
/// shape (same keys).
@immutable
class EarningsWeekModel extends EarningsWeek {
  const EarningsWeekModel({
    required super.weekString,
    super.startsOn,
    super.endsOn,
    super.totalAmount,
    super.paidAmount,
    super.pendingAmount,
    super.totalBookings,
    super.transferredAt,
    super.status,
  });

  /// Null without a `weekString` (the week can't be opened).
  static EarningsWeekModel? fromJson(Map<String, dynamic> json) {
    final weekString = JsonUtils.toText(json['weekString']);
    if (weekString == null || weekString.isEmpty) return null;
    final days = weekString.split(AppConstants.payoutWeekSeparator);
    return EarningsWeekModel(
      weekString: weekString,
      startsOn: days.length == 2 ? _day(days.first) : null,
      endsOn: days.length == 2 ? _day(days.last) : null,
      totalAmount: JsonUtils.toNum(json['totalAmount']),
      paidAmount: JsonUtils.toNum(json['paidAmount']),
      pendingAmount: JsonUtils.toNum(json['pendingAmount']),
      totalBookings: JsonUtils.toInt(json['totalBookings']),
      transferredAt: JsonUtils.fromEpochSeconds(json['transferDate']),
      status: DriverPayoutStatus.fromApi(json['status'] as String?),
    );
  }

  /// Newest week first, for the API (which sends oldest first) and the
  /// cache alike. Weeks whose `weekString` couldn't be read go last, in their
  /// original order.
  static List<EarningsWeekModel> listFromJson(Object? json) {
    final weeks = [
      for (final item in JsonUtils.toMapList(json)) ?fromJson(item),
    ];
    return [
      ...[
        for (final w in weeks)
          if (w.startsOn != null) w,
      ]..sort((a, b) => b.startsOn!.compareTo(a.startsOn!)),
      for (final w in weeks)
        if (w.startsOn == null) w,
    ];
  }

  factory EarningsWeekModel.fromEntity(EarningsWeek e) => EarningsWeekModel(
    weekString: e.weekString,
    startsOn: e.startsOn,
    endsOn: e.endsOn,
    totalAmount: e.totalAmount,
    paidAmount: e.paidAmount,
    pendingAmount: e.pendingAmount,
    totalBookings: e.totalBookings,
    transferredAt: e.transferredAt,
    status: e.status,
  );

  /// Same keys as [fromJson]; the dates are read back from `weekString`.
  Map<String, dynamic> toJson() => {
    'weekString': weekString,
    'totalAmount': totalAmount,
    'paidAmount': paidAmount,
    'pendingAmount': pendingAmount,
    'totalBookings': totalBookings,
    'transferDate': JsonUtils.toEpochSecondsOrNull(transferredAt),
    'status': status?.name,
  };

  static DateTime? _day(String value) =>
      DateTimeUtils.tryParsePattern(value, AppConstants.payoutWeekDatePattern);
}
