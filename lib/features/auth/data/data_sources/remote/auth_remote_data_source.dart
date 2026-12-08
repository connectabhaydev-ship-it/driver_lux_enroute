import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/services/services.dart';
import '../../../domain/entities/change_password_param.dart';
import '../../../domain/entities/login_param.dart';
import '../../../domain/entities/register_driver_param.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/reset_password_param.dart';
import '../../../domain/entities/user_availability_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../models/driver_model.dart';
import '../../models/request/change_password_request_model.dart';
import '../../models/request/login_request_model.dart';
import '../../models/request/register_driver_request_model.dart';
import '../../models/request/resend_otp_request_model.dart';
import '../../models/request/reset_password_request_model.dart';
import '../../models/request/user_availability_request_model.dart';
import '../../models/request/verify_otp_request_model.dart';
import '../../models/session_model.dart';

abstract class AuthRemoteDataSource {
  Future<SessionModel> login(LoginParams params);
  Future<String> checkUserAvailability(UserAvailabilityParams params);

  /// [RegisterDriverParams.documents] must already be uploaded URLs.
  Future<String> register(RegisterDriverParams params);
  Future<String> verifyOtp(VerifyOtpParams params);
  Future<String> resendOtp(ResendOtpParams params);
  Future<String> forgotPassword(String mobile);
  Future<String> resetPassword(ResetPasswordParams params);
  Future<String> changePassword(ChangePasswordParams params);
  Future<String> deleteAccount();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(
    this._api,
    this._appInfo,
    this._notifications,
    this._location,
  );

  final ApiService _api;
  final BaseAppInfoService _appInfo;
  final BaseNotificationService _notifications;
  final BaseLocationService _location;

  Map<String, dynamic> _map(Object? json) =>
      json is Map<String, dynamic> ? json : const <String, dynamic>{};

  /// `POST /api/auth/driver/login`. The body's `data` is the driver; the
  /// token comes back in the `Authorization` response header (raw JWT).
  /// There is no refresh token. A driver who isn't `active` yet gets an
  /// error whose message the login screen shows.
  @override
  Future<SessionModel> login(LoginParams params) async {
    final response = await _api.postWithHeadersApiService(
      url: ApiEndpoints.login,
      body: LoginRequestModel.fromEntity(
        params,
        version: _appInfo.version,
        deviceToken: await _notifications.deviceToken(),
      ).toJson(),
    );
    final token = response.header(NetworkConstants.authorizationHeader);
    if (token == null || token.isEmpty) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return SessionModel(
      accessToken: token,
      refreshToken: '',
      driver: DriverModel.fromJson(_map(_map(response.data)['data'])),
    );
  }

  /// Sign-up step 1 (`POST /api/driver/verify`). A taken email or mobile is
  /// a 400 whose `data` is the reason (surfaced by the error parser).
  @override
  Future<String> checkUserAvailability(UserAvailabilityParams params) async =>
      ApiMessage.readable(
        await _api.postApiService(
          url: ApiEndpoints.checkUserAvailability,
          body: UserAvailabilityRequestModel.fromEntity(params).toJson(),
        ),
      );

  /// Sign-up last step, with the `otpToken` from verifying the `DR` code.
  /// The account waits for admin approval: no session is returned.
  @override
  Future<String> register(RegisterDriverParams params) async =>
      ApiMessage.readable(
        await _api.postApiService(
          url: ApiEndpoints.register,
          body: RegisterDriverRequestModel.fromEntity(
            params,
            version: _appInfo.version,
            deviceToken: await _notifications.deviceToken(),
            // Optional: only a location already read this session, so
            // sign-up never asks for permission; left out when none.
            currentLocation: _location.cachedLocation,
          ).toJson(),
        ),
      );

  /// `data: {token, type}`; `token` is the single-use `otpToken`.
  @override
  Future<String> verifyOtp(VerifyOtpParams params) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.otpVerify,
      body: VerifyOtpRequestModel.fromEntity(params).toJson(),
    );
    final token = _map(_map(json)['data'])['token'];
    if (token == null) throw DataFormatException(appL10n.kSomethingWentWrong);
    return '$token';
  }

  /// Sends (or replaces) the code for [ResendOtpParams.purpose].
  @override
  Future<String> resendOtp(ResendOtpParams params) async => ApiMessage.of(
    await _api.postApiService(
      url: ApiEndpoints.otpCreate,
      body: ResendOtpRequestModel.fromEntity(params).toJson(),
    ),
  );

  /// Forgot password step 1: send the `DFP` code.
  @override
  Future<String> forgotPassword(String mobile) => resendOtp(
    ResendOtpParams(mobile: mobile, purpose: OtpPurpose.resetPassword),
  );

  @override
  Future<String> resetPassword(ResetPasswordParams params) async =>
      ApiMessage.readable(
        await _api.postApiService(
          url: ApiEndpoints.resetPassword,
          body: ResetPasswordRequestModel.fromEntity(params).toJson(),
        ),
      );

  /// `POST /api/auth/driver/password/change` (signed-in driver).
  @override
  Future<String> changePassword(ChangePasswordParams params) async =>
      ApiMessage.readable(
        await _api.postApiService(
          url: ApiEndpoints.changePassword,
          body: ChangePasswordRequestModel.fromEntity(params).toJson(),
        ),
      );

  @override
  Future<String> deleteAccount() async => ApiMessage.readable(
    await _api.putApiService(url: ApiEndpoints.deleteMyAccount, body: null),
  );

  @override
  Future<void> logout() => _api.postApiService(url: ApiEndpoints.logout);
}
