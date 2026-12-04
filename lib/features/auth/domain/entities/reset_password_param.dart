import 'package:meta/meta.dart';

@immutable
class ResetPasswordParams {
  const ResetPasswordParams({
    required this.mobile,
    required this.resetToken,
    required this.password,
  });
  final String mobile;

  /// The `otpToken` from `/api/otp/verify` (type `DFP`).
  final String resetToken;
  final String password;
}
