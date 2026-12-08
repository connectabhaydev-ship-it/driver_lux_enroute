import 'package:meta/meta.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/extensions/string_extensions.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../domain/entities/register_driver_param.dart';

/// Body for `POST /api/driver` (register). [documents] hold uploaded URLs.
/// Optional fields are sent only when set.
@immutable
class RegisterDriverRequestModel extends RegisterDriverParams {
  RegisterDriverRequestModel.fromEntity(
    RegisterDriverParams p, {
    required this.version,
    this.deviceToken,
    this.currentLocation,
  }) : super(
         account: p.account,
         vehicleType: p.vehicleType,
         vehicleMakerType: p.vehicleMakerType,
         vehiclePlateNumber: p.vehiclePlateNumber,
         vehicleName: p.vehicleName,
         registrationNumber: p.registrationNumber,
         documents: p.documents,
         expiries: p.expiries,
         hasAirportPermit: p.hasAirportPermit,
       );

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  /// FCM token (`BaseNotificationService.deviceToken`). Required by the API,
  /// so a placeholder is sent when there is none.
  final String? deviceToken;

  /// The device's position, when it could be read.
  final GeoPoint? currentLocation;

  Map<String, dynamic> toJson() {
    final name = vehicleName.trim();
    final registration = registrationNumber.trim();
    return {
      'fullName': account.fullName.trim(),
      'email': account.email.trim(),
      'mobile': account.phone.toApiMobile,
      'password': account.password,
      // The verify API returns the token as a number.
      'otpToken': int.tryParse(account.otpToken) ?? account.otpToken,
      'deviceToken': deviceToken ?? AppConstants.placeholderDeviceToken,
      'version': version,
      'vehicleType': ?vehicleType?.apiValue,
      'vehicleMakerType': vehicleMakerType.trim(),
      'vehiclePlateNumber': vehiclePlateNumber.trim(),
      if (name.isNotEmpty) 'vehicleName': name,
      if (registration.isNotEmpty) 'vehicleRegistrationNumber': registration,
      ...documents.toApiFields,
      ...expiries.toApiFields,
      'isAirportImage': hasAirportPermit,
      'currentLocation': ?currentLocation?.toLatLng(),
    };
  }
}
