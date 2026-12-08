import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../domain/entities/driver_entity.dart';
import '../../domain/entities/sign_up_param.dart';

/// Route `extra` for `VehicleDetailsScreen`: either the sign-up form with the
/// verified `otpToken` (sign-up step 3), or the signed-in [driver] whose
/// stored vehicle details prefill the screen (Settings → Vehicle Details).
@immutable
class VehicleDetailsArgs {
  const VehicleDetailsArgs({required SignUpParams this.account})
    : driver = null;

  const VehicleDetailsArgs.edit({required DriverEntity this.driver})
    : account = null;

  final SignUpParams? account;
  final DriverEntity? driver;

  bool get isEditing => driver != null;

  /// Dial code whose vehicle field rules apply.
  String get dialCode =>
      account?.dialCode ?? CountryPhones.split(driver?.mobile).country.dialCode;
}
