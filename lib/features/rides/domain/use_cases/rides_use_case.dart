import 'package:dartz/dartz.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../entities/ride.dart';
import '../entities/ride_assignment_result.dart';
import '../entities/ride_page.dart';
import '../repositories/rides_repository.dart';

class RidesUseCase {
  RidesUseCase(this._repository);

  final RidesRepository _repository;

  /// A page of upcoming rides from [offset]: `time=future` (scheduled and
  /// active rides plus open dispatch offers, sorted by time).
  Future<Either<Exception, RidePage>> getUpcoming({int offset = 0}) =>
      _repository.getRides(
        time: BookingTimeFilter.future,
        offset: offset,
        limit: AppConstants.defaultPageSize,
      );

  /// A page of the driver's rides on [tab] of History from [offset].
  Future<Either<Exception, RidePage>> getHistory(
    TripHistoryTab tab, {
    int offset = 0,
  }) => _repository.getRides(
    time: tab.time,
    status: tab.status,
    offset: offset,
    limit: AppConstants.defaultPageSize,
  );

  /// Accepts the open offer [ride]. On a broadcast offer the first accept
  /// wins; a later one fails (offer expired / already taken).
  Future<Either<Exception, RideAssignmentResult>> accept(Ride ride) =>
      _repository.updateAssignment(
        rideId: ride.id,
        status: DriverStatus.accept,
      );

  /// Rejects the open offer [ride]; it is hidden for this driver only.
  Future<Either<Exception, RideAssignmentResult>> reject(Ride ride) =>
      _repository.updateAssignment(
        rideId: ride.id,
        status: DriverStatus.reject,
      );

  /// Gives [ride] up: an open offer is rejected, an accepted ride is
  /// cancelled. Either way it goes back to dispatch.
  Future<Either<Exception, RideAssignmentResult>> cancel(Ride ride) =>
      ride.isRequest
      ? reject(ride)
      : _repository.updateAssignment(
          rideId: ride.id,
          status: DriverStatus.cancel,
        );
}
