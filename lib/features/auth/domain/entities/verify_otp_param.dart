import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// `/api/otp/verify`: the same [mobile] or [email] the code was sent to.
@immutable
class VerifyOtpParams {
  const VerifyOtpParams({
    required this.otp,
    required this.purpose,
    this.mobile,
    this.email,
  }) : assert((mobile == null) != (email == null), 'Pass mobile or email');

  /// With country code, as entered for `/api/otp/create`.
  final String? mobile;
  final String? email;
  final String otp;
  final OtpPurpose purpose;
}
