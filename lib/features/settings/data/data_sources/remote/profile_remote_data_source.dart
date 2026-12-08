import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../auth/data/models/driver_model.dart';
import '../../../domain/entities/update_profile_param.dart';
import '../../../domain/entities/update_vehicle_param.dart';
import '../../models/request/update_profile_request_model.dart';
import '../../models/request/update_vehicle_request_model.dart';

abstract class ProfileRemoteDataSource {
  /// The updated driver and the readable message (`''` for a plain
  /// "Success").
  Future<({DriverModel driver, String message})> updateProfile(
    UpdateProfileParams params,
  );

  /// Same call with the vehicle fields ([UpdateVehicleParams.documents]
  /// already uploaded URLs).
  Future<({DriverModel driver, String message})> updateVehicle(
    UpdateVehicleParams params,
  );
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `PUT /api/driver`: `data` is the updated driver, same shape as the
  /// login driver (the API doc has no response example).
  @override
  Future<({DriverModel driver, String message})> updateProfile(
    UpdateProfileParams params,
  ) => _put(UpdateProfileRequestModel.fromEntity(params).toJson());

  @override
  Future<({DriverModel driver, String message})> updateVehicle(
    UpdateVehicleParams params,
  ) => _put(UpdateVehicleRequestModel.fromEntity(params).toJson());

  Future<({DriverModel driver, String message})> _put(
    Map<String, dynamic> body,
  ) async {
    final json = await _api.putApiService(
      url: ApiEndpoints.updateProfile,
      body: body,
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return (
      driver: DriverModel.fromJson(data),
      message: ApiMessage.readable(json),
    );
  }
}
