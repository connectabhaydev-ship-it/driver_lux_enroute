import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'sign_up_param.dart';

/// Sign-up step 3 (`POST /api/driver`): the account form (with its
/// `otpToken`), the vehicle and the picked images. Only the
/// [DriverDocument.isRequired] images, make and plate are required; the
/// rest is optional and left out of the body when not set.
@immutable
class RegisterDriverParams {
  const RegisterDriverParams({
    required this.account,
    required this.vehicleMakerType,
    required this.vehiclePlateNumber,
    required this.documents,
    this.vehicleType,
    this.vehicleName = '',
    this.registrationNumber = '',
    this.expiries = const {},
    this.hasAirportPermit = false,
  });

  final SignUpParams account;
  final VehicleType? vehicleType;
  final String vehicleMakerType;
  final String vehiclePlateNumber;

  /// `vehicleName`: the model ("Mercedes E-Class").
  final String vehicleName;

  /// `vehicleRegistrationNumber`.
  final String registrationNumber;

  /// Local file paths from the screen; the repository uploads them and
  /// sends the resulting URLs ([withDocuments]).
  final Map<DriverDocument, String> documents;

  /// Expiry date per document with a [DriverDocument.expiryApiKey].
  final Map<DriverDocument, DateTime> expiries;

  /// `isAirportImage`.
  final bool hasAirportPermit;

  RegisterDriverParams withDocuments(Map<DriverDocument, String> documents) =>
      RegisterDriverParams(
        account: account,
        vehicleType: vehicleType,
        vehicleMakerType: vehicleMakerType,
        vehiclePlateNumber: vehiclePlateNumber,
        vehicleName: vehicleName,
        registrationNumber: registrationNumber,
        documents: documents,
        expiries: expiries,
        hasAirportPermit: hasAirportPermit,
      );
}
