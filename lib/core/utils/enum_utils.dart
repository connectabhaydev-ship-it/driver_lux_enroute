import 'package:meta/meta.dart';

@immutable
abstract final class EnumUtils {
  const EnumUtils._();

  /// Maps a backend string to an enum value, case-insensitively.
  /// Returns null if nothing matches.
  ///
  /// `EnumUtils.fromBackendKey(BookingStatus.values, json['status'], (e) => e.key)`
  static T? fromBackendKey<T extends Enum>(
    List<T> values,
    String? value,
    String Function(T) backendKey,
  ) {
    if (value == null) return null;
    final normalized = value.toLowerCase();
    for (final item in values) {
      if (backendKey(item).toLowerCase() == normalized) return item;
    }
    return null;
  }
}
