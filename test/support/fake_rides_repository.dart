import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_assignment_result.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_page.dart';
import 'package:driver_lux_enroute/features/rides/domain/repositories/rides_repository.dart';

/// Answers the booking list with pages of [rides] (or [error]) and records
/// each call (`list[:<time>][:<status>]:<offset>`, `<driverStatus>:<id>`).
class FakeRidesRepository implements RidesRepository {
  FakeRidesRepository({this.rides = const [], this.error, this.message = ''});

  final List<Ride> rides;
  final Exception? error;

  /// The readable message an assignment update answers with.
  final String message;
  final List<String> calls = [];

  /// The `sortBy` / `sortOrder` of the last list call.
  (BookingSortBy?, SortOrder?)? lastSort;

  @override
  Future<Either<Exception, Ride?>> getRide(String rideId) async {
    calls.add('get:$rideId');
    if (error case final e?) return Left(e);
    return Right(rides.where((r) => r.id == rideId).firstOrNull);
  }

  @override
  Future<Either<Exception, RidePage>> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) async {
    calls.add(['list', ?time?.name, ?status?.name, '$offset'].join(':'));
    lastSort = (sortBy, sortOrder);
    if (error case final e?) return Left(e);
    return Right(
      RidePage(
        rides: rides.skip(offset).take(limit).toList(),
        totalCount: rides.length,
      ),
    );
  }

  @override
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  }) async {
    calls.add('${status.name}:$rideId');
    return error == null
        ? Right(RideAssignmentResult(message: message))
        : Left(error!);
  }

  /// The last trail sent with a status update.
  List<GeoPoint>? lastTrail;

  @override
  Future<Either<Exception, RideAssignmentResult>> updateRideStatus({
    required String rideId,
    required BookingStatus status,
    List<GeoPoint>? trail,
  }) async {
    calls.add('status:${status.name}:$rideId');
    lastTrail = trail;
    return error == null
        ? Right(RideAssignmentResult(message: message))
        : Left(error!);
  }

  @override
  Future<Either<Exception, String>> rateRider({
    required String rideId,
    int? rating,
    String? remarks,
  }) async {
    calls.add('rate:${rating ?? 'skip'}:$rideId');
    return error == null ? Right(message) : Left(error!);
  }
}
