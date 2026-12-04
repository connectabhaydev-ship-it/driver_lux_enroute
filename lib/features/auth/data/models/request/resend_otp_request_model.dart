import 'package:meta/meta.dart';

import '../../../domain/entities/resend_otp_param.dart';
import 'otp_target_json.dart';

@immutable
class ResendOtpRequestModel extends ResendOtpParams with OtpTargetJson {
  ResendOtpRequestModel.fromEntity(ResendOtpParams p)
    : super(mobile: p.mobile, email: p.email, purpose: p.purpose);

  Map<String, dynamic> toJson() => {...otpTargetJson, 'type': purpose.apiCode};
}
