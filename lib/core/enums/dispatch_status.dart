import '../utils/enum_utils.dart';

/// Auto-dispatch of a booking to drivers (`dispatchStatus`).
enum DispatchStatus {
  none,
  searching,
  accepted,
  manual,

  /// Every dispatch round ended without a driver.
  exhausted;

  /// The API value, or null when unknown.
  static DispatchStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
