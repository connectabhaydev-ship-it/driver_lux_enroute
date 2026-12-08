import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/earnings_overview.dart';
import '../entities/earnings_week_details.dart';
import '../repositories/earnings_repository.dart';

class EarningsUseCase {
  EarningsUseCase(this._repository);

  final EarningsRepository _repository;

  /// The weekly summary for [filter], then the details
  /// of [week] when it's still in the list, else of the latest week. No weeks → an empty
  /// overview, without a second call.
  Future<Either<Exception, EarningsOverview>> getOverview(
    EarningsFilter filter, {
    String? week,
  }) async {
    final summary = await _repository.getWeeklySummary(status: filter.status);
    return summary.fold(Left.new, (weeks) async {
      if (weeks.isEmpty) return const Right(EarningsOverview());
      final selected = weeks.any((w) => w.weekString == week)
          ? week!
          : weeks.first.weekString;
      final details = await getWeekDetails(selected, filter);
      return details.map(
        (d) => EarningsOverview(
          weeks: weeks,
          selectedWeek: selected,
          details: {selected: d},
        ),
      );
    });
  }

  /// The rides and total of one [week] under [filter].
  Future<Either<Exception, EarningsWeekDetails>> getWeekDetails(
    String week,
    EarningsFilter filter,
  ) => _repository.getWeekDetails(week, status: filter.status);
}
