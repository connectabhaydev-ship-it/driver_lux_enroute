import 'package:credit_card_type_detector/credit_card_type_detector.dart';
import 'package:meta/meta.dart';

import '../constants/app_strings.dart';

/// Card-network detection. The only file that imports
/// `credit_card_type_detector`, so the package can be swapped here.
@immutable
abstract final class CardUtils {
  const CardUtils._();

  static final _nonDigits = RegExp(r'\D');
  static final _expiry = RegExp(
    '^(\\d{2})${RegExp.escape(AppStrings.groupSeparator)}(\\d{4})\$',
  );

  /// Month and year of an `MM/YYYY` expiry, or null when it isn't in that
  /// shape. The month range is not checked here (see `AppValidators`).
  static ({int month, int year})? parseExpiry(String value) {
    final match = _expiry.firstMatch(value.trim());
    if (match == null) return null;
    return (
      month: int.parse(match.group(1)!),
      year: int.parse(match.group(2)!),
    );
  }

  /// `MM-YYYY` text of an expiry (`03-2030`).
  static String formatExpiry(int month, int year) =>
      '${month.toString().padLeft(2, '0')}${AppStrings.groupSeparator}$year';

  /// Whether a card expiring at the end of [month]/[year] has expired
  /// ([now] for tests).
  static bool isExpired(int month, int year, {DateTime? now}) {
    final today = now ?? DateTime.now();
    return year < today.year || (year == today.year && month < today.month);
  }

  /// [number] without separators.
  static String digitsOnly(String number) => number.replaceAll(_nonDigits, '');

  /// Best-matching network for a full or partial card [number] (separators
  /// ignored), or null when it's empty or matches none. The package returns
  /// every network for empty input, hence the explicit check.
  static CardNetwork? detect(String number) {
    final digits = number.replaceAll(_nonDigits, '');
    if (digits.isEmpty) return null;
    final types = detectCCType(digits);
    if (types.isEmpty) return null;
    final type = types.first;
    return CardNetwork(
      id: type.type,
      name: type.prettyType,
      lengths: List.unmodifiable(type.lengths),
      cvvLength: type.securityCode.length,
    );
  }
}

/// A card network (Visa, Mastercard, Amex …) and its number / CVV rules.
@immutable
class CardNetwork {
  const CardNetwork({
    required this.id,
    required this.name,
    required this.lengths,
    required this.cvvLength,
  });

  /// Stable id (`visa`, `mastercard`, `american_express` …), e.g. to pick a logo.
  final String id;
  final String name;

  /// Valid card-number lengths.
  final List<int> lengths;
  final int cvvLength;
}
