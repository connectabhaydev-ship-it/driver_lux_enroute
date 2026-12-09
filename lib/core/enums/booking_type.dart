import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// How a ride is booked: point to point ("Pickup / Drop Off") or by the hour.
/// UI text: [BookingTypeX].
enum BookingType {
  pointToPoint('pickupDropOff'),
  hourly('hourly');

  const BookingType(this.apiKey);

  /// The booking API's `type` value (also a vehicle's `mode` entry).
  final String apiKey;

  /// The API value, or null when unknown.
  static BookingType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.apiKey);

  bool get isHourly => this == BookingType.hourly;
}

/// UI text for [BookingType].
extension BookingTypeX on BookingType {
  /// "Pickup / Drop Off", "Option for Hourly".
  String label(AppLocalizations l10n) => switch (this) {
    BookingType.pointToPoint => l10n.kPickupDropOff,
    BookingType.hourly => l10n.kOptionForHourly,
  };

  /// Ride Request title: "Pick & Drop Ride", "Hourly Ride".
  String requestTitle(AppLocalizations l10n) => switch (this) {
    BookingType.pointToPoint => l10n.kRideRequestPointToPoint,
    BookingType.hourly => l10n.kRideRequestHourly,
  };
}
