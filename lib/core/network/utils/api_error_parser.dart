import 'package:dio/dio.dart';
import 'package:meta/meta.dart';

/// Extracts a readable message from API error bodies, in this order:
/// 1. `{data: "..."}` or `{data: {message}}`: this backend's real reason; its `message` is a
///    generic word like "Failure" (`{statusCode, message: Failure, data: Invalid credentials!}`);
/// 2. `{message}`, `{msg}`;
/// 3. `{error: "..."}`, `{error: {field: [..]}}`, `{errors: [{message}]}`,
///    `{errors: {field: [..]}}`.
@immutable
abstract final class ApiErrorParser {
  const ApiErrorParser._();

  /// Returns null when the body has no recognisable message.
  static String? message(Response<dynamic>? response) {
    final data = response?.data;
    if (data is! Map) return null;

    final reason = data['data'];
    if (reason is String && reason.trim().isNotEmpty) return reason;
    final nested = reason is Map ? reason['message'] : null;
    if (nested is String && nested.trim().isNotEmpty) return nested;

    for (final key in const ['message', 'msg']) {
      final value = data[key];
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }

    for (final key in const ['error', 'errors']) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
      if (value is Map && value.isNotEmpty) {
        return value.values.map(_first).join('\n');
      }
      if (value is List && value.isNotEmpty) {
        return value
            .map(
              (e) => e is Map && e['message'] != null
                  ? e['message'].toString()
                  : e.toString(),
            )
            .join('\n');
      }
    }
    return null;
  }

  /// The body's machine-readable `code` (e.g. `OFFER_TAKEN`), else null.
  static String? code(Response<dynamic>? response) {
    final data = response?.data;
    final code = data is Map ? data['code'] : null;
    return code is String && code.trim().isNotEmpty ? code.trim() : null;
  }

  static String _first(Object? value) => value is List && value.isNotEmpty
      ? value.first.toString()
      : value.toString();
}
