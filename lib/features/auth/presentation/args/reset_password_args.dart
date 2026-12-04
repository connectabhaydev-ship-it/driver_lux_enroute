import 'package:flutter/foundation.dart';

/// Route `extra` for [ResetPasswordScreen].
@immutable
class ResetPasswordArgs {
  const ResetPasswordArgs({required this.mobile, required this.resetToken});

  final String mobile;

  /// The `otpToken` from `/api/otp/verify`.
  final String resetToken;
}
