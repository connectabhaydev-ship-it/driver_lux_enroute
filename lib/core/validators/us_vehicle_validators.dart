import 'package:meta/meta.dart';

import 'vehicle_validators.dart';

/// United States vehicle rules (dial code `+1`). Plates are issued by each
/// state: 1–8 letters and digits, optionally split by a space or hyphen
/// (vanity plates included). Registration numbers have no national format,
/// so they keep the general pattern with a US-sized range.
@immutable
final class UsVehicleValidators extends VehicleValidators {
  const UsVehicleValidators();

  @override
  int get plateMaxChars => 8;

  @override
  int get registrationMinChars => 4;

  @override
  int get registrationMaxChars => 20;
}
