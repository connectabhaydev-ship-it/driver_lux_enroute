/// Why a one-time code is sent and verified (one common verify screen).
///
/// [apiCode] is the OTP `type` the API expects (`/api/otp/create`, `/verify`).
/// `create` fails for the sign-up / update types if the mobile is already
/// registered, and for the reset types if it isn't.
enum OtpPurpose {
  /// Customer sign-up: verifying returns the `otpToken` sent to register.
  signUp('UR'),

  /// Customer profile update (mobile / email change).
  updateUser('UU'),

  /// Customer "forgot password": verifying returns the `otpToken` for reset.
  resetPassword('FP');

  const OtpPurpose(this.apiCode);

  final String apiCode;
}
