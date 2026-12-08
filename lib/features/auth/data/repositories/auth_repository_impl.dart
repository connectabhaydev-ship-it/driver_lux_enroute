import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../domain/entities/change_password_param.dart';
import '../../domain/entities/driver_entity.dart';
import '../../domain/entities/login_param.dart';
import '../../domain/entities/register_driver_param.dart';
import '../../domain/entities/resend_otp_param.dart';
import '../../domain/entities/reset_password_param.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/entities/sign_up_param.dart';
import '../../domain/entities/user_availability_param.dart';
import '../../domain/entities/verify_otp_param.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/remote/auth_remote_data_source.dart';
import '../services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remote,
    required this._authService,
    required this._fileUpload,
  });

  final AuthRemoteDataSource _remote;
  final AuthService _authService;
  final BaseFileUploadService _fileUpload;

  @override
  Future<Either<Exception, SessionEntity>> login(LoginParams params) =>
      guardCall(() async {
        final session = await _remote.login(params);
        await _authService.startSession(session);
        return session;
      });

  /// Checks the email and mobile are free, then sends the `DR` code.
  @override
  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params) =>
      guardCall(() async {
        await _remote.checkUserAvailability(
          UserAvailabilityParams(email: params.email, mobile: params.phone),
        );
        return _remote.resendOtp(
          ResendOtpParams(mobile: params.phone, purpose: OtpPurpose.signUp),
        );
      });

  /// Checks the new email / mobile is free, then sends the code to it.
  @override
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  ) => guardCall(() async {
    await _remote.checkUserAvailability(
      UserAvailabilityParams(email: params.email, mobile: params.mobile),
    );
    return _remote.resendOtp(params);
  });

  /// Uploads every document image (in parallel), then registers with the
  /// URLs. Does not sign the driver in: the account awaits approval.
  @override
  Future<Either<Exception, String>> registerDriver(
    RegisterDriverParams params,
  ) => guardCall(() async {
    final entries = params.documents.entries.toList();
    final urls = await Future.wait([
      for (final entry in entries) _fileUpload.uploadImage(entry.value),
    ]);
    return _remote.register(
      params.withDocuments({
        for (var i = 0; i < entries.length; i++) entries[i].key: urls[i],
      }),
    );
  });

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) =>
      guardCall(() => _remote.verifyOtp(params));

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      guardCall(() => _remote.resendOtp(params));

  @override
  Future<Either<Exception, String>> forgotPassword(String mobile) =>
      guardCall(() => _remote.forgotPassword(mobile));

  @override
  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params) =>
      guardCall(() => _remote.resetPassword(params));

  @override
  Future<Either<Exception, String>> changePassword(
    ChangePasswordParams params,
  ) => guardCall(() => _remote.changePassword(params));

  /// Soft-deletes the driver (`PUT /api/driver/delete/my/account`); the
  /// session is cleared only once the call succeeds.
  @override
  Future<Either<Exception, String>> deleteAccount() => guardCall(() async {
    final message = await _remote.deleteAccount();
    await _authService.clearSession();
    return message;
  });

  /// Best effort on the server; always clears the local session.
  @override
  Future<Either<Exception, void>> logout() async {
    try {
      await _remote.logout();
    } on Exception {
      // Signing out locally must not depend on the network.
    } finally {
      await _authService.clearSession();
    }
    return const Right(null);
  }

  @override
  DriverEntity? get currentDriver => _authService.session?.driver;

  @override
  Future<DriverEntity?> updateCurrentDriver(DriverEntity driver) =>
      _authService.updateDriver(driver);
}
