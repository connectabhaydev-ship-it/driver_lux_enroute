import 'package:meta/meta.dart';

import '../../../domain/entities/login_param.dart';

@immutable
class LoginRequestModel extends LoginParams {
  LoginRequestModel.fromEntity(
    LoginParams p, {
    required this.version,
    this.deviceToken,
  }) : super(email: p.email, password: p.password);

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  /// FCM token for push (`BaseNotificationService.deviceToken`); optional
  /// here, so it's left out when there is none.
  final String? deviceToken;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
    if (deviceToken != null) 'deviceToken': deviceToken,
    'version': version,
  };
}
