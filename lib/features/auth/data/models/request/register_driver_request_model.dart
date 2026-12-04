import 'package:meta/meta.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/register_driver_param.dart';

/// Body for `POST /api/driver` (register). [documents] hold uploaded URLs.
@immutable
class RegisterDriverRequestModel extends RegisterDriverParams {
  RegisterDriverRequestModel.fromEntity(
    RegisterDriverParams p, {
    required this.version,
    this.deviceToken,
  }) : super(
         account: p.account,
         vehicleType: p.vehicleType,
         vehicleMakerType: p.vehicleMakerType,
         vehiclePlateNumber: p.vehiclePlateNumber,
         documents: p.documents,
       );

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  /// FCM token (`BaseNotificationService.deviceToken`). Required by the API,
  /// so a placeholder is sent when there is none.
  final String? deviceToken;

  Map<String, dynamic> toJson() => {
    'fullName': account.fullName.trim(),
    'email': account.email.trim(),
    'mobile': account.phone.toApiMobile,
    'password': account.password,
    // The verify API returns the token as a number.
    'otpToken': int.tryParse(account.otpToken) ?? account.otpToken,
    'deviceToken': deviceToken ?? AppConstants.placeholderDeviceToken,
    'version': version,
    'vehicleType': vehicleType.apiValue,
    'vehicleMakerType': vehicleMakerType.trim(),
    'vehiclePlateNumber': vehiclePlateNumber.trim(),
    for (final entry in documents.entries) entry.key.apiKey: entry.value,
  };
}
