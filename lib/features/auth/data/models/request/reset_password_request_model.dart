import 'package:meta/meta.dart';

import '../../../../../core/extensions/string_extensions.dart';

import '../../../domain/entities/reset_password_param.dart';

@immutable
class ResetPasswordRequestModel extends ResetPasswordParams {
  ResetPasswordRequestModel.fromEntity(ResetPasswordParams p)
    : super(mobile: p.mobile, resetToken: p.resetToken, password: p.password);

  /// [resetToken] is the `otpToken` from `/api/otp/verify`, sent as a number.
  Map<String, dynamic> toJson() => {
    'mobile': mobile.toApiMobile,
    'newPassword': password,
    'otpToken': int.tryParse(resetToken) ?? resetToken,
  };
}
