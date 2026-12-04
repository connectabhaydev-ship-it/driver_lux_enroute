import 'package:meta/meta.dart';

import '../../../domain/entities/verify_otp_param.dart';
import 'otp_target_json.dart';

@immutable
class VerifyOtpRequestModel extends VerifyOtpParams with OtpTargetJson {
  VerifyOtpRequestModel.fromEntity(VerifyOtpParams p)
    : super(mobile: p.mobile, email: p.email, otp: p.otp, purpose: p.purpose);

  /// The API takes `otp` as a number; the field only accepts digits.
  Map<String, dynamic> toJson() => {
    ...otpTargetJson,
    'otp': int.tryParse(otp) ?? otp,
    'type': purpose.apiCode,
  };
}
