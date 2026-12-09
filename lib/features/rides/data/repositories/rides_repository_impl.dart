import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../domain/entities/ride_assignment_result.dart';
import '../../domain/entities/ride_page.dart';
import '../../domain/repositories/rides_repository.dart';
import '../data_sources/remote/rides_remote_data_source.dart';

class RidesRepositoryImpl implements RidesRepository {
  RidesRepositoryImpl(this._remote);

  final RidesRemoteDataSource _remote;

  @override
  Future<Either<Exception, RidePage>> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
  }) => guardCall(
    () => _remote.getRides(
      time: time,
      offset: offset,
      limit: limit,
      status: status,
    ),
  );

  @override
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  }) =>
      guardCall(() => _remote.updateAssignment(rideId: rideId, status: status));
}
