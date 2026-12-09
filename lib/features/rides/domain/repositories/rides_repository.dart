import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../entities/ride.dart';
import '../entities/ride_assignment_result.dart';
import '../entities/ride_page.dart';

abstract class RidesRepository {
  /// One page of the driver's rides, filtered by [time] and/or [status] and
  /// ordered by [sortBy] / [sortOrder] (each only when given). Keep the sort
  /// the same across pages of one list, or rows repeat or go missing.
  Future<Either<Exception, RidePage>> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  });

  /// One ride by id; null when the driver can no longer see it.
  Future<Either<Exception, Ride?>> getRide(String rideId);

  /// Accepts, rejects or cancels [rideId]; the updated booking and the server's
  /// readable message.
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  });

  /// Moves [rideId] to [status] ([trail] with `completed`); the updated
  /// booking and the server's readable message.
  Future<Either<Exception, RideAssignmentResult>> updateRideStatus({
    required String rideId,
    required BookingStatus status,
    List<GeoPoint>? trail,
  });

  /// Rates the rider of [rideId], or skips it when [rating] is null; the
  /// server's readable message.
  Future<Either<Exception, String>> rateRider({
    required String rideId,
    int? rating,
    String? remarks,
  });
}
