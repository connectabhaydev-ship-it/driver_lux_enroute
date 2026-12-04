import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'sign_up_param.dart';

/// Sign-up step 3 (`POST /api/driver`): the account form (with its
/// `otpToken`), the vehicle and one image per [DriverDocument].
@immutable
class RegisterDriverParams {
  const RegisterDriverParams({
    required this.account,
    required this.vehicleType,
    required this.vehicleMakerType,
    required this.vehiclePlateNumber,
    required this.documents,
  });

  final SignUpParams account;
  final VehicleType vehicleType;
  final String vehicleMakerType;
  final String vehiclePlateNumber;

  /// Local file paths from the screen; the repository uploads them and
  /// sends the resulting URLs ([withDocuments]).
  final Map<DriverDocument, String> documents;

  RegisterDriverParams withDocuments(Map<DriverDocument, String> documents) =>
      RegisterDriverParams(
        account: account,
        vehicleType: vehicleType,
        vehicleMakerType: vehicleMakerType,
        vehiclePlateNumber: vehiclePlateNumber,
        documents: documents,
      );
}
