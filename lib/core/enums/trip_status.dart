import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';

/// Where a trip stands. Pending, assigned and live trips are upcoming;
/// completed / cancelled ones are past. UI text and colour: [TripStatusX].
enum TripStatus {
  driverPending,
  driverAssigned,

  /// The driver is on the way to the pickup.
  driverEnRoute,

  /// The driver is at the pickup (waiting time may be running).
  driverArrived,

  /// The ride is under way.
  onTrip,
  completed,
  cancelled;

  /// Not finished: shown under Upcoming.
  bool get isUpcoming => this != completed && this != cancelled;

  /// The rider can still cancel: until the ride starts.
  bool get canCancel => isUpcoming && this != onTrip;
}

/// UI text and colours for [TripStatus].
extension TripStatusX on TripStatus {
  /// "Driver pending", "Driver assigned", "Driver on the way",
  /// "Driver arrived", "On trip", "Completed", "Cancelled".
  String label(AppLocalizations l10n) => switch (this) {
    TripStatus.driverPending => l10n.kDriverPending,
    TripStatus.driverAssigned => l10n.kDriverAssigned,
    TripStatus.driverEnRoute => l10n.kDriverEnRoute,
    TripStatus.driverArrived => l10n.kDriverArrived,
    TripStatus.onTrip => l10n.kTripOnTrip,
    TripStatus.completed => l10n.kTripCompleted,
    TripStatus.cancelled => l10n.kTripCancelled,
  };

  /// Yellow pending, gray assigned, info while live, green completed, red
  /// cancelled.
  AppTone get tone => switch (this) {
    TripStatus.driverPending => AppTone.warning,
    TripStatus.driverAssigned => AppTone.neutral,
    TripStatus.driverEnRoute ||
    TripStatus.driverArrived ||
    TripStatus.onTrip => AppTone.info,
    TripStatus.completed => AppTone.success,
    TripStatus.cancelled => AppTone.error,
  };

  /// Text / dot colour of the status.
  Color color(ColorScheme colors) => tone.color(colors);
}
