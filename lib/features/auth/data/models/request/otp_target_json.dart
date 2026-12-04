import '../../../../../core/extensions/string_extensions.dart';

/// The target body shared by `/api/otp/create`, `/api/otp/verify` and
/// `/api/driver/verify`:
/// `mobile` (with `+`) or `email`, whichever is set.
mixin OtpTargetJson {
  String? get mobile;
  String? get email;

  Map<String, dynamic> get otpTargetJson {
    final phone = mobile;
    final mail = email;
    return {
      if (phone != null) 'mobile': phone.toApiMobile,
      if (mail != null) 'email': mail.trim(),
    };
  }
}
