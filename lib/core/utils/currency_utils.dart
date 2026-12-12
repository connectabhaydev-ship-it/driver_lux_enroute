import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

import '../constants/app_constants.dart';

@immutable
abstract final class CurrencyUtils {
  const CurrencyUtils._();

  /// `format(80)` → `$80.00`; `628.265` → `$628.27`. Every amount is rounded
  /// half up to [AppConstants.currencyDecimals] places (see [round]), so the
  /// same value reads the same everywhere. The currency defaults to the app's
  /// single [AppConstants.currencyCode]; pass [currencyCode] only when the API
  /// sends one for that amount.
  static String format(
    num amount, {
    String currencyCode = AppConstants.currencyCode,
    String? locale,
  }) => NumberFormat.simpleCurrency(
    name: currencyCode,
    locale: locale,
    decimalDigits: AppConstants.currencyDecimals,
  ).format(round(amount));

  /// Rounds [amount] half up (away from zero) to
  /// [AppConstants.currencyDecimals] places. The small nudge absorbs binary
  /// float error (`628.265` is stored as `628.26499…`).
  static double round(num amount) {
    final factor = math.pow(10, AppConstants.currencyDecimals);
    final nudge = amount.isNegative ? -_epsilon : _epsilon;
    return (amount * factor + nudge).round() / factor;
  }

  static const double _epsilon = 1e-6;
}
