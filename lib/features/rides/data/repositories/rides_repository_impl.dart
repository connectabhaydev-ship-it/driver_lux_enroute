import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../domain/entities/ride.dart';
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
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) => guardCall(
    () => _remote.getRides(
      time: time,
      offset: offset,
      limit: limit,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    ),
  );

  @override
  Future<Either<Exception, Ride?>> getRide(String rideId) =>
      guardCall(() => _remote.getRide(rideId));

  @override
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  }) =>
      guardCall(() => _remote.updateAssignment(rideId: rideId, status: status));

  @override
  Future<Either<Exception, RideAssignmentResult>> updateRideStatus({
    required String rideId,
    required BookingStatus status,
    List<GeoPoint>? trail,
  }) => guardCall(
    () =>
        _remote.updateRideStatus(rideId: rideId, status: status, trail: trail),
  );

  @override
  Future<Either<Exception, String>> rateRider({
    required String rideId,
    int? rating,
    String? remarks,
  }) => guardCall(
    () => _remote.rateRider(rideId: rideId, rating: rating, remarks: remarks),
  );
}
