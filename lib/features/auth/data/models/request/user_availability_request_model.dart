import 'package:meta/meta.dart';

import '../../../domain/entities/user_availability_param.dart';
import 'otp_target_json.dart';

/// Body for `POST /api/driver/verify`: only the fields that are set.
@immutable
class UserAvailabilityRequestModel extends UserAvailabilityParams
    with OtpTargetJson {
  UserAvailabilityRequestModel.fromEntity(UserAvailabilityParams p)
    : super(email: p.email, mobile: p.mobile);

  Map<String, dynamic> toJson() => otpTargetJson;
}
