import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

@immutable
abstract final class CurrencyUtils {
  const CurrencyUtils._();

  /// `format(80, currencyCode: 'USD')` → `$80`; `80.5` → `$80.50`.
  static String format(
    num amount, {
    required String currencyCode,
    String? locale,
  }) => NumberFormat.simpleCurrency(
    name: currencyCode,
    locale: locale,
    decimalDigits: amount % 1 == 0 ? 0 : 2,
  ).format(amount);
}
