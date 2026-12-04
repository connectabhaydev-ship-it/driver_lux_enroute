import '../localization/l10n/app_localizations.dart';

/// Which place of a ride is being chosen. UI text: [LocationFieldX].
enum LocationField {
  pickup,
  dropOff;

  bool get isPickup => this == LocationField.pickup;
}

/// UI text for [LocationField].
extension LocationFieldX on LocationField {
  /// Field placeholder: "Current Location", "Where are you going?".
  String hint(AppLocalizations l10n) => switch (this) {
    LocationField.pickup => l10n.kCurrentLocation,
    LocationField.dropOff => l10n.kWhereAreYouGoing,
  };

  /// Map picker button: "Select Pickup", "Select Drop".
  String selectLabel(AppLocalizations l10n) => switch (this) {
    LocationField.pickup => l10n.kSelectPickup,
    LocationField.dropOff => l10n.kSelectDrop,
  };
}
