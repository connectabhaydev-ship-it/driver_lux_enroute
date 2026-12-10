import 'package:meta/meta.dart';

import 'date_time_utils.dart';

/// Reads loosely typed API values: this backend sometimes sends numbers as
/// strings, with stray spaces (`"canScheduleBeforeSeconds": " 5184000"`),
/// `""` for "not set" and `0` for "no time yet".
@immutable
abstract final class JsonUtils {
  const JsonUtils._();

  /// A number from a `num` or a numeric string; null otherwise.
  static num? toNum(Object? value) => switch (value) {
    final num v => v,
    final String v => num.tryParse(v.trim()),
    _ => null,
  };

  /// [toNum] as an `int` (`"4"` → 4).
  static int? toInt(Object? value) => toNum(value)?.toInt();

  /// `true` only for `true` / `"true"`.
  static bool toBool(Object? value) =>
      value == true || (value is String && value.toLowerCase() == 'true');

  /// A non-blank string; null for `""`, other types or null.
  static String? toText(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  /// Epoch seconds → local time; null for `0`, negatives or non-numbers.
  static DateTime? fromEpochSeconds(Object? value) {
    final seconds = toInt(value);
    if (seconds == null || seconds <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      seconds * Duration.millisecondsPerSecond,
    );
  }

  /// Epoch milliseconds → local time; null for `0`, negatives or
  /// non-numbers (e.g. a location fix's `recordedAt`).
  static DateTime? fromEpochMillis(Object? value) {
    final millis = toInt(value);
    if (millis == null || millis <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// Local time → epoch seconds (the API's time format).
  static int toEpochSeconds(DateTime at) =>
      at.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;

  /// [toEpochSeconds], or null without a time.
  static int? toEpochSecondsOrNull(DateTime? at) =>
      at == null ? null : toEpochSeconds(at);

  /// Local time → the API's ISO-8601 (UTC) string, or null without a time.
  static String? toIsoOrNull(DateTime? at) => at?.toUtc().toIso8601String();

  /// An ISO-8601 string → local time; null otherwise.
  static DateTime? toDate(Object? value) =>
      value is String ? DateTimeUtils.tryParseLocal(value) : null;

  /// A JSON object, or null.
  static Map<String, dynamic>? toMap(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  /// The JSON objects in a list (other items skipped); empty otherwise.
  static List<Map<String, dynamic>> toMapList(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map) Map<String, dynamic>.from(item),
  ];

  /// The strings in a list (others skipped); empty otherwise.
  static List<String> toStringList(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];
}
