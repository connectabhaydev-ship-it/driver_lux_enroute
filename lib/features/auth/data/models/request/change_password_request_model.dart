import 'package:meta/meta.dart';

import '../../../domain/entities/change_password_param.dart';

@immutable
class ChangePasswordRequestModel extends ChangePasswordParams {
  ChangePasswordRequestModel.fromEntity(ChangePasswordParams p)
    : super(oldPassword: p.oldPassword, newPassword: p.newPassword);

  Map<String, dynamic> toJson() => {
    'oldPassword': oldPassword,
    'newPassword': newPassword,
  };
}
