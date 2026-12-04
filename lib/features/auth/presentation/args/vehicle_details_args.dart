import 'package:meta/meta.dart';

import '../../domain/entities/sign_up_param.dart';

/// Route `extra` for `VehicleDetailsScreen`: the sign-up form with the
/// verified `otpToken` (sign-up step 3).
@immutable
class VehicleDetailsArgs {
  const VehicleDetailsArgs({required this.account});

  final SignUpParams account;
}
