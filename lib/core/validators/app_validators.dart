import 'package:meta/meta.dart';

import '../constants/app_constants.dart';
import '../constants/country_phone_metadata.dart';
import '../localization/app_l10n.dart';
import '../utils/card_utils.dart';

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
  static final _nonDigitsRegex = RegExp(r'\D');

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

  /// Card number of a known network ([CardUtils.detect]) with one of its
  /// lengths, Luhn-valid. Separators are ignored.
  static String? cardNumber(String? value) {
    final digits = (value ?? '').replaceAll(_nonDigitsRegex, '');
    if (digits.isEmpty) return appL10n.kCardNumberRequired;
    final network = CardUtils.detect(digits);
    if (network == null ||
        !network.lengths.contains(digits.length) ||
        !_passesLuhn(digits)) {
      return appL10n.kInvalidCardNumber;
    }
    return null;
  }

  static String? cardHolderName(String? value) => _name(
    value,
    appL10n.kCardHolderNameRequired,
    appL10n.kInvalidCardHolderName,
  );

  /// `MM-YYYY`, a real month, not before the current month ([now] for tests).
  static String? cardExpiry(String? value, {DateTime? now}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kExpiryDateRequired;
    final expiry = CardUtils.parseExpiry(v);
    if (expiry == null) return appL10n.kInvalidExpiryDate;
    final (:month, :year) = expiry;
    if (month < DateTime.january || month > DateTime.december) {
      return appL10n.kInvalidExpiryDate;
    }
    if (CardUtils.isExpired(month, year, now: now)) {
      return appL10n.kCardExpired;
    }
    return null;
  }

  /// CVV with the length of [cardNumber]'s network (Amex 4, most others 3);
  /// any of 3–4 digits when the network is unknown.
  static String? cvv(String? value, {String? cardNumber}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.kCvvRequired;
    final expected = cardNumber == null
        ? null
        : CardUtils.detect(cardNumber)?.cvvLength;
    final validLength = expected == null
        ? v.length >= AppConstants.cvvMinLength &&
              v.length <= AppConstants.cvvMaxLength
        : v.length == expected;
    if (!_digitsRegex.hasMatch(v) || !validLength) return appL10n.kInvalidCvv;
    return null;
  }

  /// Luhn checksum over [digits].
  static bool _passesLuhn(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var d = int.parse(digits[digits.length - 1 - i]);
      if (i.isOdd) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
    }
    return sum % 10 == 0;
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
