import 'package:meta/meta.dart';

import '../constants/app_constants.dart';
import '../constants/country_phone_metadata.dart';
import '../localization/app_l10n.dart';

/// `TextFormField` validators. Each returns null when valid, otherwise a
/// localized message: `validator: AppValidators.email`.
@immutable
abstract final class AppValidators {
  const AppValidators._();

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9]+([._%+-]?[a-zA-Z0-9]+)*@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$',
  );

  /// ≥ 8 chars with a lowercase, an uppercase, a digit and a symbol.
  static final _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^\w\s]).{8,}$',
  );

  /// Letters, single spaces between words, ≥ 2 chars.
  static final _nameRegex = RegExp(
    r"^(?=.{2,}$)[\p{L}'-]+(?: [\p{L}'-]+)*$",
    unicode: true,
  );
  static final _usernameRegex = RegExp(r'^[A-Za-z0-9_-]+$');
  static final _mobileRegex = RegExp(r'^\d{7,15}$');
  static final _digitsRegex = RegExp(r'^\d+$');

  /// Airline code (2–3 letters/digits) + 1–4 digits + optional suffix.
  static final _flightNumberRegex = RegExp(
    r'^[A-Za-z0-9]{2,3}\s?\d{1,4}[A-Za-z]?$',
  );

  static String? required(String? value) =>
      _isBlank(value) ? appL10n.kFieldRequired : null;

  // ── Booking (Where to?) ──
  static String? pickupLocation(String? value) =>
      _isBlank(value) ? appL10n.kPickupLocationRequired : null;

  static String? dropOffLocation(String? value) =>
      _isBlank(value) ? appL10n.kDropOffLocationRequired : null;

  static String? bookingHours(String? value) =>
      _isBlank(value) ? appL10n.kHoursRequired : null;

  static String? pickupTime(String? value) =>
      _isBlank(value) ? appL10n.kPickupTimeRequired : null;

  static String? airportTerminal(String? value) =>
      _isBlank(value) ? appL10n.kTerminalRequired : null;

  static String? flightNumber(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kFlightNumberRequired;
    if (!_flightNumberRegex.hasMatch(v)) return appL10n.kInvalidFlightNumber;
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kEmailRequired;
    if (!_emailRegex.hasMatch(v)) return appL10n.kInvalidEmail;
    return null;
  }

  /// Strong password, for sign-up and reset.
  static String? password(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kPasswordRequired;
    if (!_passwordRegex.hasMatch(v)) return appL10n.kInvalidPassword;
    return null;
  }

  /// Login only checks presence; strength rules may have changed since sign-up.
  static String? loginPassword(String? value) =>
      _isBlank(value) ? appL10n.kPasswordRequired : null;

  static String? confirmPassword(String? value, String? original) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kConfirmPasswordRequired;
    if (v != (original?.trim() ?? '')) return appL10n.kPasswordDoNotMatch;
    return null;
  }

  static String? newPassword(String? value, {String? oldPassword}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kNewPasswordRequired;
    if (!_passwordRegex.hasMatch(v)) return appL10n.kInvalidNewPassword;
    if (v == oldPassword?.trim()) return appL10n.kOldNewCannotBeSame;
    return null;
  }

  static String? name(String? value) =>
      _name(value, appL10n.kNameRequired, appL10n.kInvalidName);

  static String? firstName(String? value) =>
      _name(value, appL10n.kFirstNameRequired, appL10n.kInvalidFirstName);

  static String? lastName(String? value) =>
      _name(value, appL10n.kLastNameRequired, appL10n.kInvalidLastName);

  static String? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kUsernameEmpty;
    if (v.length < 3 || v.length > 16) return appL10n.kUsernameLengthError;
    if (!_usernameRegex.hasMatch(v)) return appL10n.kUsernameInvalidChars;
    return null;
  }

  /// Digits only (no country code), 7–15 long.
  static String? mobile(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kMobileNumberRequired;
    if (!_mobileRegex.hasMatch(v)) return appL10n.kInvalidMobileNumber;
    return null;
  }

  /// Mobile number (digits only, no dial code) valid for [country]:
  /// one of its lengths and, when known, its leading digits.
  static String? Function(String?) mobileFor(CountryPhoneMetadata country) =>
      (value) {
        final v = value?.trim() ?? '';
        if (v.isEmpty) return appL10n.kMobileNumberRequired;
        if (!country.isValidNationalNumber(v)) {
          return appL10n.kInvalidMobileForCountry(country.name);
        }
        return null;
      };

  static String? otp(String? value, {int length = AppConstants.otpLength}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kOtpRequired;
    if (!_digitsRegex.hasMatch(v)) return appL10n.kOtpDigitsOnly;
    if (v.length != length) return appL10n.kOtpWrongLength(length);
    return null;
  }

  static bool _isBlank(String? value) => value == null || value.trim().isEmpty;

  static String? _name(
    String? value,
    String requiredMessage,
    String invalidMessage,
  ) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return requiredMessage;
    if (!_nameRegex.hasMatch(v)) return invalidMessage;
    return null;
  }
}
