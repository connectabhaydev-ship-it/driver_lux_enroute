import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../domain/entities/earnings_week.dart';
import '../../domain/entities/earnings_week_details.dart';
import '../../domain/repositories/earnings_repository.dart';
import '../data_sources/remote/earnings_remote_data_source.dart';

class EarningsRepositoryImpl implements EarningsRepository {
  EarningsRepositoryImpl(this._remote);

  final EarningsRemoteDataSource _remote;

  @override
  Future<Either<Exception, List<EarningsWeek>>> getWeeklySummary({
    DriverPayoutStatus? status,
  }) => guardCall(() => _remote.getWeeklySummary(status: status));

  @override
  Future<Either<Exception, EarningsWeekDetails>> getWeekDetails(
    String weekString, {
    DriverPayoutStatus? status,
  }) => guardCall(() => _remote.getWeekDetails(weekString, status: status));
}
