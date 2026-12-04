import '../utils/enum_utils.dart';

/// A vehicle's class (`vehicleType`).
enum VehicleType {
  sedan,
  suv,
  businessSuv,
  firstClass;

  /// The API value, or null when unknown.
  static VehicleType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);
}
