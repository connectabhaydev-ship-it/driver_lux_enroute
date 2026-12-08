import 'package:meta/meta.dart';

import '../localization/app_l10n.dart';
import 'us_vehicle_validators.dart';

/// Vehicle field validators (make, model, plate, registration number) for
/// one country. Each country with its own rules is a subclass in its own
/// file, listed in [_byDialCode]; every other country uses these general
/// rules. Make and plate are required (`POST /api/driver`); model and
/// registration number are checked only when filled.
///
/// ```dart
/// final rules = VehicleValidators.forDialCode(account.dialCode);
/// CustomFormField(validator: rules.plateNumber, …);
/// ```
@immutable
class VehicleValidators {
  const VehicleValidators();

  /// The rules for the country of a phone dial code (`+1` → US).
  factory VehicleValidators.forDialCode(String dialCode) =>
      _byDialCode[dialCode] ?? const VehicleValidators();

  /// Countries with their own rules. Add a country here with its own
  /// subclass; `+1` covers the US (and Canada, which shares the code).
  static const Map<String, VehicleValidators> _byDialCode = {
    '+1': UsVehicleValidators(),
  };

  /// Most letters and digits a plate holds (separators not counted).
  int get plateMaxChars => 12;

  /// Registration number length range (separators not counted).
  int get registrationMinChars => 3;
  int get registrationMaxChars => 25;

  /// Longest make / model accepted.
  int get makeMaxChars => 30;
  int get modelMaxChars => 40;

  /// Letters/digits groups split by a single space or hyphen (`7ABC 123`).
  static final _codeRegex = RegExp(r'^[A-Za-z0-9]+(?:[ -][A-Za-z0-9]+)*$');

  /// Starts with a letter; letters, digits, spaces and `. & ' -`
  /// ("Mercedes-Benz", "Land Rover").
  static final _makeRegex = RegExp(r"^[A-Za-z][A-Za-z0-9 .&'-]*$");

  /// Starts with a letter or digit; also `. / + & ' -` ("E-Class", "F-150").
  static final _modelRegex = RegExp(r"^[A-Za-z0-9][A-Za-z0-9 ./+&'-]*$");

  static final _separatorRegex = RegExp(r'[ -]');

  /// Vehicle make ("Mercedes"); required.
  String? make(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return appL10n.kFieldIsRequired(appL10n.kVehicleMake);
    if (text.length < 2 ||
        text.length > makeMaxChars ||
        !_makeRegex.hasMatch(text)) {
      return appL10n.kVehicleMakeInvalid;
    }
    return null;
  }

  /// Vehicle model / name ("Mercedes E-Class"); optional.
  String? model(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (text.length > modelMaxChars || !_modelRegex.hasMatch(text)) {
      return appL10n.kVehicleNameInvalid;
    }
    return null;
  }

  /// Licence plate ("7ABC123"); required.
  String? plateNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return appL10n.kFieldIsRequired(appL10n.kVehiclePlateNumber);
    }
    final chars = _codeLength(text);
    if (!_codeRegex.hasMatch(text) || chars > plateMaxChars) {
      return appL10n.kVehiclePlateNumberInvalid(plateMaxChars);
    }
    return null;
  }

  /// Vehicle registration number; optional.
  String? registrationNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final chars = _codeLength(text);
    if (!_codeRegex.hasMatch(text) ||
        chars < registrationMinChars ||
        chars > registrationMaxChars) {
      return appL10n.kVehicleRegistrationNumberInvalid(
        registrationMinChars,
        registrationMaxChars,
      );
    }
    return null;
  }

  static int _codeLength(String text) =>
      text.replaceAll(_separatorRegex, '').length;
}
