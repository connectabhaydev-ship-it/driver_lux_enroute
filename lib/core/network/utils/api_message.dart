import 'package:meta/meta.dart';

import '../constants/network_constants.dart';

/// Reads the user-facing message from an API envelope.
@immutable
abstract final class ApiMessage {
  const ApiMessage._();

  /// `data` when it is a string (e.g. "Verification code generated
  /// successfully"), otherwise the envelope's `message`.
  static String of(Object? json) {
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final data = map['data'];
    if (data is String && data.trim().isNotEmpty) return data;
    return '${map['message'] ?? ''}';
  }

  /// Like [of], but `''` when the server only says "Success", so the UI
  /// shows its own text instead.
  static String readable(Object? json) {
    final message = of(json);
    return message.toLowerCase() ==
            NetworkConstants.genericSuccessMessage.toLowerCase()
        ? ''
        : message;
  }
}
