import 'package:meta/meta.dart';

@immutable
class SignUpParams {
  const SignUpParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    this.otpToken = '',
  });
  final String fullName;
  final String email;

  /// With country code.
  final String phone;
  final String password;

  /// Single-use token from verifying the sign-up (`DR`) code; empty until then.
  final String otpToken;

  SignUpParams withOtpToken(String token) => SignUpParams(
    fullName: fullName,
    email: email,
    phone: phone,
    password: password,
    otpToken: token,
  );
}
