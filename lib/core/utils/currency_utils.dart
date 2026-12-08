import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

import '../constants/app_constants.dart';

@immutable
abstract final class CurrencyUtils {
  const CurrencyUtils._();

  /// `format(80)` → `$80`; `80.5` → `$80.50`. The currency defaults to the
  /// app's single [AppConstants.currencyCode]; pass [currencyCode] only when
  /// the API sends one for that amount.
  static String format(
    num amount, {
    String currencyCode = AppConstants.currencyCode,
    String? locale,
  }) => NumberFormat.simpleCurrency(
    name: currencyCode,
    locale: locale,
    decimalDigits: amount % 1 == 0 ? 0 : 2,
  ).format(amount);
}
