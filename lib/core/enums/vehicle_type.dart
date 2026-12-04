import '../localization/l10n/app_localizations.dart';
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

  /// The value the API expects (`sedan`, `businessSuv` …).
  String get apiValue => name;
}

/// UI text for [VehicleType].
extension VehicleTypeX on VehicleType {
  /// "Sedan" / "SUV" / "Business SUV" / "First Class".
  String label(AppLocalizations l10n) => switch (this) {
    VehicleType.sedan => l10n.kVehicleTypeSedan,
    VehicleType.suv => l10n.kVehicleTypeSuv,
    VehicleType.businessSuv => l10n.kVehicleTypeBusinessSuv,
    VehicleType.firstClass => l10n.kVehicleTypeFirstClass,
  };
}
