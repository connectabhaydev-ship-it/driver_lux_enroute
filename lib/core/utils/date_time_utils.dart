import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

import '../constants/constants.dart';

@immutable
abstract final class DateTimeUtils {
  const DateTimeUtils._();

  /// `65` → `01:05` (minutes:seconds), e.g. for an OTP resend timer.
  static String formatSeconds(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  /// `Duration(seconds: 3725)` → `01:02:05`.
  static String formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Formats [date] with an `intl` [pattern] in [locale] (default: current Intl locale).
  /// Spaces inside the result are non-breaking, so a date or time never
  /// wraps mid-way ("3:00 / pm"); lines break only at the separators around it.
  static String format(DateTime date, String pattern, {String? locale}) =>
      DateFormat(pattern, locale).format(date).replaceAll(' ', _nbsp);

  static const String _nbsp = '\u00A0';

  /// A day range: `Sep 28 – Oct 4, 2026`, with both years when they differ
  /// (`Dec 28, 2026 – Jan 3, 2027`).
  static String formatDayRange(DateTime start, DateTime end) {
    final startPattern = start.year == end.year
        ? AppConstants.shortDayPattern
        : AppConstants.shortDayYearPattern;
    return '${format(start, startPattern)}${AppStrings.rangeSeparator}'
        '${format(end, AppConstants.shortDayYearPattern)}';
  }

  /// Parses [value] written in an `intl` [pattern]; null if empty or invalid.
  static DateTime? tryParsePattern(String? value, String pattern) =>
      value == null || value.trim().isEmpty
      ? null
      : DateFormat(pattern).tryParseStrict(value.trim());

  /// Parses an ISO-8601 string to local time; null if invalid.
  static DateTime? tryParseLocal(String? value) =>
      value == null ? null : DateTime.tryParse(value)?.toLocal();

  /// Short relative time: `5s ago`, `3m ago`, `2h ago`, `4d ago`, `1w ago`, `2mo ago`, `1y ago`.
  /// Pass [now] in tests.
  static String timeAgo(DateTime dateTime, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(dateTime);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7}w ago';
    if (diff.inDays < 365) return '${diff.inDays ~/ 30}mo ago';
    return '${diff.inDays ~/ 365}y ago';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
