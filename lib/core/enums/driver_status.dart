import '../utils/enum_utils.dart';

/// Where a booking's driver assignment stands (`driverStatus`).
enum DriverStatus {
  assignmentPending,
  assigned,
  accept,
  reject,
  cancel;

  /// The API value, or null when unknown.
  static DriverStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
