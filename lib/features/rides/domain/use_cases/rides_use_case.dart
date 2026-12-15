import 'package:dartz/dartz.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../entities/ride.dart';
import '../entities/ride_assignment_result.dart';
import '../entities/ride_page.dart';
import '../repositories/rides_repository.dart';

class RidesUseCase {
  RidesUseCase(this._repository);

  final RidesRepository _repository;

  /// A page of the driver's rides on [tab] of History from [offset].
  /// Upcoming holds scheduled and active rides plus open dispatch offers.
  Future<Either<Exception, RidePage>> getHistory(
    TripHistoryTab tab, {
    int offset = 0,
  }) => _repository.getRides(
    time: tab.time,
    status: tab.status,
    sortBy: tab.sortBy,
    sortOrder: tab.sortOrder,
    offset: offset,
    limit: AppConstants.defaultPageSize,
  );

  /// A page of the rides under way (on the way, arrived, on trip) from
  /// [offset], soonest pickup first.
  Future<Either<Exception, RidePage>> getOngoing({int offset = 0}) =>
      _repository.getRides(
        time: BookingTimeFilter.present,
        sortBy: BookingSortBy.scheduledDate,
        sortOrder: SortOrder.asc,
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

  /// Moves [ride] to [status] (its next step). `completed` on a
  /// point-to-point ride sends the trip's GPS [trail], from which the server
  /// computes the miles; with fewer than two points recorded, the pickup and
  /// drop-off frame it so the server still gets a path.
  Future<Either<Exception, RideAssignmentResult>> moveTo(
    Ride ride,
    BookingStatus status, {
    List<GeoPoint> trail = const [],
  }) => _repository.updateRideStatus(
    rideId: ride.id,
    status: status,
    trail: status == BookingStatus.completed && !(ride.type?.isHourly ?? false)
        ? (trail.length >= 2
              ? trail
              : [?ride.pickupLocation, ...trail, ?ride.dropOffLocation])
        : null,
  );

  /// Rates the rider of [ride] 0–5 with optional [remarks].
  Future<Either<Exception, String>> rateRider(
    Ride ride, {
    required int rating,
    String remarks = '',
  }) => _repository.rateRider(
    rideId: ride.id,
    rating: rating,
    remarks: remarks.trim(),
  );

  /// Skips rating the rider of [ride].
  Future<Either<Exception, String>> skipRating(Ride ride) =>
      _repository.rateRider(rideId: ride.id);
}
