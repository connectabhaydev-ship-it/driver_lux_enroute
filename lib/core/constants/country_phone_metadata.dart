import 'package:meta/meta.dart';

/// Dial code and mobile-number rules for one country (see [CountryPhones]).
@immutable
class CountryPhoneMetadata {
  const CountryPhoneMetadata({
    required this.isoCode,
    required this.name,
    required this.dialCode,
    required this.nationalNumberLengths,
    required this.formatGroups,
    this.nationalPrefix,
    this.leadingDigitsPattern,
  });

  /// ISO 3166-1 alpha-2, e.g. `US`.
  final String isoCode;

  /// English country name (data, not translated).
  final String name;

  /// With the plus, e.g. `+1`.
  final String dialCode;

  /// Valid mobile lengths without the dial code.
  final List<int> nationalNumberLengths;

  /// Digit groups for display (`[3, 3, 4]` → `555 123 4567`).
  final List<int> formatGroups;

  /// Trunk prefix dialled at home (`0` in the UK), not part of the number.
  final String? nationalPrefix;

  /// First digits a mobile number must start with, when known.
  final RegExp? leadingDigitsPattern;

  /// Regional-indicator letters start here: `A` (0x41) + this = 🇦.
  static const int _flagOffset = 0x1F1E6 - 0x41;

  String get dialDigits => dialCode.substring(1);

  int get maxNationalLength =>
      nationalNumberLengths.reduce((a, b) => a > b ? a : b);

  /// Flag emoji built from [isoCode] (`US` → 🇺🇸).
  String get flagEmoji => String.fromCharCodes(
    isoCode.toUpperCase().codeUnits.map((unit) => unit + _flagOffset),
  );

  /// Whether [nationalNumber] (digits only) is a valid mobile length and
  /// prefix for this country.
  bool isValidNationalNumber(String nationalNumber) =>
      nationalNumberLengths.contains(nationalNumber.length) &&
      (leadingDigitsPattern?.hasMatch(nationalNumber) ?? true);

  /// The full number the API expects, e.g. `+15551234567`.
  String fullNumber(String nationalNumber) =>
      '$dialCode${nationalNumber.trim()}';

  @override
  bool operator ==(Object other) =>
      other is CountryPhoneMetadata && other.isoCode == isoCode;

  @override
  int get hashCode => isoCode.hashCode;
}
