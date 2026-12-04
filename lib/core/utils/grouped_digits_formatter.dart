import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/app_strings.dart';

/// Keeps digits only and joins fixed-size [groups] with [separator]:
/// `[4, 4, 4, 4]` → `1234-5678-9012-3456` (card number), `[2, 4]` → `12-2030`
/// (expiry). Digits beyond the groups are dropped. A separator is only added
/// before a following digit, so backspace never gets stuck on one.
@immutable
class GroupedDigitsFormatter extends TextInputFormatter {
  const GroupedDigitsFormatter(
    this.groups, {
    this.separator = AppStrings.groupSeparator,
  });

  final List<int> groups;
  final String separator;

  static final _nonDigits = RegExp(r'\D');

  int get maxDigits => groups.fold(0, (sum, size) => sum + size);

  /// Formats raw [input] (any non-digits are ignored).
  String format(String input) {
    final digits = _digits(input);
    final out = StringBuffer();
    var start = 0;
    for (final size in groups) {
      if (start >= digits.length) break;
      if (start > 0) out.write(separator);
      final end = (start + size).clamp(0, digits.length);
      out.write(digits.substring(start, end));
      start = end;
    }
    return out.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = format(newValue.text);
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsBefore = _digits(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: _offsetAfter(digitsBefore).clamp(0, text.length),
      ),
    );
  }

  String _digits(String input) {
    final digits = input.replaceAll(_nonDigits, '');
    return digits.length > maxDigits ? digits.substring(0, maxDigits) : digits;
  }

  /// Text offset just after the [count]-th digit.
  int _offsetAfter(int count) {
    var separators = 0;
    var boundary = 0;
    for (final size in groups) {
      boundary += size;
      if (count > boundary) separators++;
    }
    return count + separators * separator.length;
  }
}
