import 'package:meta/meta.dart';

@immutable
class SignUpParams {
  const SignUpParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    this.dialCode = '',
    this.profilePicPath = '',
    this.otpToken = '',
  });
  final String fullName;
  final String email;

  /// With country code.
  final String phone;
  final String password;

  /// The picked country's dial code (`+1`); picks the vehicle field rules
  /// on Vehicle Details (`VehicleValidators.forDialCode`). Not sent.
  final String dialCode;

  /// Local image picked on Sign up; uploaded with the Vehicle Details
  /// documents (`DriverDocument.profilePic`).
  final String profilePicPath;

  /// Single-use token from verifying the sign-up (`DR`) code; empty until then.
  final String otpToken;

  SignUpParams withOtpToken(String token) => SignUpParams(
    fullName: fullName,
    email: email,
    phone: phone,
    password: password,
    dialCode: dialCode,
    profilePicPath: profilePicPath,
    otpToken: token,
  );
}
