import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// `/api/otp/create`: the code goes to [mobile] (SMS) or [email], never both.
@immutable
class ResendOtpParams {
  const ResendOtpParams({required this.purpose, this.mobile, this.email})
    : assert((mobile == null) != (email == null), 'Pass mobile or email');

  /// With country code.
  final String? mobile;
  final String? email;
  final OtpPurpose purpose;
}
