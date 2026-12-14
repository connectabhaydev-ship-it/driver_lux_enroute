import '../localization/l10n/app_localizations.dart';

/// The unit trip distances are shown in. The API meters trips in miles;
/// the app's choice is `AppConstants.distanceUnit`.
enum DistanceUnit {
  miles,
  kilometres;

  /// Metres in a mile.
  static const double metersPerMile = 1609.344;

  /// Kilometres in a mile.
  static const double _kmPerMile = metersPerMile / 1000;

  /// [meters] (e.g. a Google route's length) in miles.
  static num milesFromMeters(num meters) => meters / metersPerMile;

  /// [miles] (the API's value) in this unit.
  num fromMiles(num miles) => switch (this) {
    DistanceUnit.miles => miles,
    DistanceUnit.kilometres => miles * _kmPerMile,
  };
}

/// UI text of a [DistanceUnit].
extension DistanceUnitX on DistanceUnit {
  /// Short unit label shown after a distance (`2.32 mi`).
  String label(AppLocalizations l10n) => switch (this) {
    DistanceUnit.miles => l10n.kDistanceUnitMiles,
    DistanceUnit.kilometres => l10n.kDistanceUnitKilometres,
  };
}
