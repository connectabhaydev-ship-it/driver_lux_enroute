import '../../../../../core/network/network.dart';
import '../../../domain/entities/app_version_check_params.dart';
import '../../models/app_update_status_model.dart';
import '../../models/request/app_version_check_request_model.dart';

/// App version API (public, no token).
abstract class AppUpdateRemoteDataSource {
  Future<AppUpdateStatusModel> checkVersion(AppVersionCheckParams params);
}

class AppUpdateRemoteDataSourceImpl implements AppUpdateRemoteDataSource {
  AppUpdateRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/version/check` → `{ forceUpdate, optionalUpdate, message }`.
  /// The doc has no response example: the flags are read from `data` when
  /// the usual envelope wraps them, else from the body itself.
  @override
  Future<AppUpdateStatusModel> checkVersion(
    AppVersionCheckParams params,
  ) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.versionCheck,
      queryParams: AppVersionCheckRequestModel(params).toQuery(),
    );
    if (json is! Map<String, dynamic>) return const AppUpdateStatusModel();
    final data = json['data'];
    return AppUpdateStatusModel.fromJson(
      data is Map<String, dynamic> ? data : json,
    );
  }
}
