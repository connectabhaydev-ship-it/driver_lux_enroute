import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/earnings_week.dart';
import '../entities/earnings_week_details.dart';

abstract class EarningsRepository {
  /// Payout weeks, newest first; only [status] weeks when given.
  Future<Either<Exception, List<EarningsWeek>>> getWeeklySummary({
    DriverPayoutStatus? status,
  });

  /// The rides and total of [weekString] ([status] filter when given).
  Future<Either<Exception, EarningsWeekDetails>> getWeekDetails(
    String weekString, {
    DriverPayoutStatus? status,
  });
}
