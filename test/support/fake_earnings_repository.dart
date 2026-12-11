import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week_details.dart';
import 'package:driver_lux_enroute/features/earnings/domain/repositories/earnings_repository.dart';

/// Answers the Driver Payments calls with [weeks] and [details] (by week),
/// recording each call. `status` filters [weeks]. Default: no weeks.
class FakeEarningsRepository implements EarningsRepository {
  FakeEarningsRepository({this.weeks = const [], this.details = const {}});

  final List<EarningsWeek> weeks;
  final Map<String, EarningsWeekDetails> details;
  final List<String> calls = [];

  /// Weeks whose details call fails.
  final Set<String> failing = {};

  @override
  Future<Either<Exception, List<EarningsWeek>>> getWeeklySummary({
    DriverPayoutStatus? status,
  }) async {
    calls.add(status == null ? 'summary' : 'summary:${status.name}');
    return Right([
      for (final w in weeks)
        if (status == null || w.status == status) w,
    ]);
  }

  @override
  Future<Either<Exception, EarningsWeekDetails>> getWeekDetails(
    String weekString, {
    DriverPayoutStatus? status,
  }) async {
    calls.add('details:$weekString');
    if (failing.contains(weekString)) return Left(Exception(weekString));
    return Right(
      details[weekString] ?? EarningsWeekDetails(weekString: weekString),
    );
  }
}
