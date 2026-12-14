import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';
import 'route_leg.dart';

/// Where a ride stands for this driver, in the driver's own words (never
/// the rider's "Driver assigned" wording). Offers, accepted and live rides are
/// upcoming; completed, cancelled and rejected ones are not. UI text and
/// colour: [TripStatusX].
enum TripStatus {
  /// An open offer the driver can still accept or reject.
  request,

  /// The driver accepted it; not started yet.
  accepted,

  /// The driver is on the way to the pickup.
  enRoute,

  /// The driver is at the pickup (waiting time may be running).
  arrived,

  /// The ride is under way.
  onTrip,
  completed,
  cancelled,

  /// The driver turned the offer down.
  rejected;

  /// Not finished and still the driver's: shown under Upcoming.
  bool get isUpcoming =>
      this != completed && this != cancelled && this != rejected;

  /// The rider's personal details (name, phone, photo) may be shown: only
  /// while the ride is the driver's and not finished (accepted → on trip).
  bool get showsRiderDetails =>
      this == accepted || this == enRoute || this == arrived || this == onTrip;

  /// The rider is on board: the driver heads to the drop-off, not the pickup.
  bool get headsToDropOff => this == onTrip;

  /// The driver can still give the ride up: accepted, until it starts.
  bool get canCancel => this == accepted || this == enRoute || this == arrived;

  /// The live route to show: the driver's way to the pickup until they
  /// arrive, then pickup → drop-off. Hourly rides have no route after the
  /// pickup (the driver can go anywhere); offers and finished rides have
  /// none.
  RouteLeg? routeLeg({required bool hourly}) => switch (this) {
    accepted || enRoute => RouteLeg.toPickup,
    arrived || onTrip => hourly ? null : RouteLeg.toDropOff,
    request || completed || cancelled || rejected => null,
  };
}

/// UI text and colours for [TripStatus].
extension TripStatusX on TripStatus {
  /// "New request", "Accepted", "On the way to pickup", "At pickup",
  /// "On ride", "Completed", "Cancelled", "Rejected".
  String label(AppLocalizations l10n) => switch (this) {
    TripStatus.request => l10n.kNewRideRequest,
    TripStatus.accepted => l10n.kTripAccepted,
    TripStatus.enRoute => l10n.kTripEnRoute,
    TripStatus.arrived => l10n.kTripArrived,
    TripStatus.onTrip => l10n.kTripOnTrip,
    TripStatus.completed => l10n.kTripCompleted,
    TripStatus.cancelled => l10n.kTripCancelled,
    TripStatus.rejected => l10n.kTripRejected,
  };

  /// Palette only, distinct within each list. Upcoming: yellow request,
  /// gray accepted, black on the way / at pickup, green on ride. History:
  /// green completed, red cancelled / rejected.
  AppTone get tone => switch (this) {
    TripStatus.request => AppTone.warning,
    TripStatus.accepted => AppTone.neutral,
    TripStatus.enRoute || TripStatus.arrived => AppTone.inverse,
    TripStatus.onTrip || TripStatus.completed => AppTone.success,
    TripStatus.cancelled || TripStatus.rejected => AppTone.error,
  };

  /// Text / dot colour of the status.
  Color color(ColorScheme colors) => tone.color(colors);
}
