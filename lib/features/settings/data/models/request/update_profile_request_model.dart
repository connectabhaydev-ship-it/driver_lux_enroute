import 'package:meta/meta.dart';

import '../../../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/update_profile_param.dart';

/// Body for `PUT /api/driver`: only the fields being changed (a partial
/// update). `otpToken` is sent as a number.
@immutable
class UpdateProfileRequestModel extends UpdateProfileParams {
  UpdateProfileRequestModel.fromEntity(UpdateProfileParams p)
    : super(
        fullName: p.fullName,
        profilePic: p.profilePic,
        email: p.email,
        mobile: p.mobile,
        otpToken: p.otpToken,
      );

  Map<String, dynamic> toJson() {
    final name = fullName;
    final newEmail = email;
    final newMobile = mobile;
    final token = otpToken;
    return {
      if (name != null) 'fullName': name.trim(),
      'profilePic': ?profilePic,
      if (newEmail != null) 'email': newEmail.trim(),
      if (newMobile != null) 'mobile': newMobile.toApiMobile,
      if (token != null) 'otpToken': int.tryParse(token) ?? token,
    };
  }
}
