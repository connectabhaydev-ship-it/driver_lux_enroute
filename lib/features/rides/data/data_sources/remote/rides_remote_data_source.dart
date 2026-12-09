import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/ride_assignment_result.dart';
import '../../../domain/entities/ride_page.dart';
import '../../models/ride_model.dart';

abstract class RidesRemoteDataSource {
  Future<RidePage> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
  });

  /// The updated booking and the server's readable message.
  Future<RideAssignmentResult> updateAssignment({
    required String rideId,
    required DriverStatus status,
  });
}

class RidesRemoteDataSourceImpl implements RidesRemoteDataSource {
  RidesRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/booking?[time=][&status=]&offset=&limit=` →
  /// `data.{ totalCount, bookingList }`.
  @override
  Future<RidePage> getRides({
    BookingTimeFilter? time,
    required int offset,
    required int limit,
    BookingStatus? status,
  }) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.bookings,
      queryParams: {
        if (time != null) 'time': time.apiKey,
        'offset': offset,
        'limit': limit,
        if (status != null) 'status': status.name,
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
