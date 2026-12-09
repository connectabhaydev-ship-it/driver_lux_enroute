import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/ride_assignment_result.dart';
import '../entities/ride_page.dart';

abstract class RidesRepository {
  /// One page of the driver's rides, filtered by [time] and/or [status]
  /// (each only when given).
  Future<Either<Exception, RidePage>> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
  });

  /// Accepts, rejects or cancels [rideId]; the updated booking and the server's
  /// readable message.
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  });
}
