import 'package:dartz/dartz.dart';

import '../entities/change_password_param.dart';
import '../entities/driver_entity.dart';
import '../entities/login_param.dart';
import '../entities/register_driver_param.dart';
import '../entities/resend_otp_param.dart';
import '../entities/reset_password_param.dart';
import '../entities/session_entity.dart';
import '../entities/sign_up_param.dart';
import '../entities/verify_otp_param.dart';

abstract class AuthRepository {
  /// Signs in and starts the session.
  Future<Either<Exception, SessionEntity>> login(LoginParams params);

  /// Sign-up step 1: fails if the email or mobile is taken, otherwise texts
  /// the sign-up code. Returns the server message.
  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params);

  /// Sign-up last step: uploads the document images and creates the driver
  /// (pending approval, no session). Returns the server message.
  Future<Either<Exception, String>> registerDriver(RegisterDriverParams params);

  /// Verifies a code; returns the single-use `otpToken`.
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params);

  Future<Either<Exception, String>> resendOtp(ResendOtpParams params);

  Future<Either<Exception, String>> forgotPassword(String mobile);

  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params);

  /// Changes the signed-in driver's password; returns the readable message.
  Future<Either<Exception, String>> changePassword(ChangePasswordParams params);

  /// Soft-deletes the signed-in driver, then clears the local session;
  /// returns the readable message.
  Future<Either<Exception, String>> deleteAccount();

  /// Tells the server (best effort), then clears the local session.
  Future<Either<Exception, void>> logout();

  /// The signed-in driver from the current session, or null when signed out.
  DriverEntity? get currentDriver;

  /// Checks the new email / mobile in [params] is free, then sends the code.
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  );

  /// Merges [driver] into the session driver and persists it. Returns the
  /// merged driver, or null when signed out.
  Future<DriverEntity?> updateCurrentDriver(DriverEntity driver);
}
