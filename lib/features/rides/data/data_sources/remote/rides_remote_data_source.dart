import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_assignment_result.dart';
import '../../../domain/entities/ride_page.dart';
import '../../models/ride_model.dart';

abstract class RidesRemoteDataSource {
  Future<RidePage> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  });

  /// One ride by id; null when the driver can no longer see it (an offer
  /// another driver took, or a ride moved away).
  Future<Ride?> getRide(String rideId);

  /// The updated booking and the server's readable message.
  Future<RideAssignmentResult> updateAssignment({
    required String rideId,
    required DriverStatus status,
  });

  /// Moves [rideId] to [status]; [trail] (`[[lat, lng], …]`) goes with
  /// `completed` when given. The updated booking and the server's message.
  Future<RideAssignmentResult> updateRideStatus({
    required String rideId,
    required BookingStatus status,
    List<GeoPoint>? trail,
  });

  /// Rates the rider of [rideId] (0–5, optional [remarks]), or skips it when
  /// [rating] is null. The server's readable message.
  Future<String> rateRider({
    required String rideId,
    int? rating,
    String? remarks,
  });
}

class RidesRemoteDataSourceImpl implements RidesRemoteDataSource {
  RidesRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/booking?[time=][&status=][&sortBy=&sortOrder=]&offset=&limit=` →
  /// `data.{ totalCount, bookingList }`.
  @override
  Future<RidePage> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.bookings,
      queryParams: {
        if (time != null) 'time': time.apiKey,
        'offset': offset,
        'limit': limit,
        if (status != null) 'status': status.name,
        if (sortBy != null) 'sortBy': sortBy.apiKey,
        if (sortOrder != null) 'sortOrder': sortOrder.apiKey,
      },
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    final rides = RideModel.listFromJson(data['bookingList']);
    return RidePage(
      rides: rides,
      totalCount: JsonUtils.toInt(data['totalCount']) ?? rides.length,
    );
  }

  /// `GET /api/booking?bookingId=` → `data.bookingList` with the one ride
  /// (same shape as the list); empty when it isn't the driver's any more.
  @override
  Future<Ride?> getRide(String rideId) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.bookings,
      queryParams: {'bookingId': rideId},
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return RideModel.listFromJson(data['bookingList'])
        .where((r) => r.id == rideId)
        .firstOrNull;
  }

  /// `PUT /api/booking/driver/assignment/status` with
  /// `{ bookingId, driverStatus }` → `{ booking }`.
  @override
  Future<RideAssignmentResult> updateAssignment({
    required String rideId,
    required DriverStatus status,
  }) async {
    final json = await _api.putApiService(
      url: ApiEndpoints.driverAssignmentStatus,
      body: {'bookingId': rideId, 'driverStatus': status.name},
    );
    return _rideResult(json);
  }

  /// `PUT /api/booking/ride/current/status` with `{ bookingId, status
  /// [, coordinates] }` → `data.booking` (the full booking, `userDetails`
  /// included), like the assignment answer.
  @override
  Future<RideAssignmentResult> updateRideStatus({
    required String rideId,
    required BookingStatus status,
    List<GeoPoint>? trail,
  }) async {
    final json = await _api.putApiService(
      url: ApiEndpoints.rideCurrentStatus,
      body: {
        'bookingId': rideId,
        'status': status.name,
        if (trail != null)
          'coordinates': [
            for (final p in trail) [p.latitude, p.longitude],
          ],
      },
    );
    return _rideResult(json);
  }

  /// `POST /api/rating/driver` with `{ bookingId, rating, remarks }`, or
  /// `{ bookingId, isRatingSkippedByDriver: true }` to skip → `data` is the
  /// message ("Rating submitted successfully").
  @override
  Future<String> rateRider({
    required String rideId,
    int? rating,
    String? remarks,
  }) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.rateRider,
      body: {
        'bookingId': rideId,
        if (rating == null)
          'isRatingSkippedByDriver': true
        else ...{
          'rating': rating,
          if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
        },
      },
    );
    return ApiMessage.readable(json);
  }

  /// `data.booking` and the message.
  RideAssignmentResult _rideResult(Object? json) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final booking = data is Map<String, dynamic>
        ? JsonUtils.toMap(data['booking'])
        : null;
    return RideAssignmentResult(
      ride: booking == null ? null : RideModel.fromJson(booking),
      message: ApiMessage.readable(json),
    );
  }
}
