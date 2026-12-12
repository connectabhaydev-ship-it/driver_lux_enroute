import 'package:meta/meta.dart';

// Non-localized strings. User-facing text goes in the ARB files.
@immutable
abstract final class AppStrings {
  const AppStrings._();

  /// Placeholder shown in an empty OTP box.
  static const String otpPlaceholder = '—';

  /// Separator between inline links ("Terms and Conditions · Privacy Policy").
  static const String dotSeparator = '·';

  /// Shown when a value is missing (e.g. no user name).
  static const String emptyValue = '--';

  /// One dot of [LoadingDots] (a value that is still loading).
  static const String loadingDot = '.';

  /// Cut-off mark for text drawn on a canvas (map labels).
  static const String ellipsis = '…';

  /// Between the two ends of a date range (`Sep 28 – Oct 4, 2026`).
  static const String rangeSeparator = ' – ';

  /// Masked card number before the last four digits.
  static const String maskedCardPrefix = 'xxxx-xxxx-xxxx-';

  /// Between digit groups in a card number or expiry (`1234-5678`, `12-2030`).
  static const String groupSeparator = '-';

  /// International prefix the API expects before a mobile number (`+1555…`).
  static const String phonePlus = '+';
}
