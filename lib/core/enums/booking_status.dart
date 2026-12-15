import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';
import 'trip_status.dart';

/// Where a booking stands on the server (`status`).
enum BookingStatus {
  scheduled,
  enRoute,
  arrived,
  onTrip,
  completed,
  cancelled,
  rescheduled;

  /// The API value, or null when unknown.
  static BookingStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);

  bool get isCancelled => this == BookingStatus.cancelled;

  /// The driver is on the way, waiting at the pickup or on the trip.
  bool get isActive => this == enRoute || this == arrived || this == onTrip;

  /// Moving to this step needs the driver's location and notifications on:
  /// the rider follows the car, and the trip's GPS trail gives the miles.
  bool get needsPermissions => this == enRoute || this == onTrip;

  /// The next step in the ride's strict order (`scheduled` → `enRoute` →
  /// `arrived` → `onTrip` → `completed`); null once it can't move on.
  BookingStatus? get next => switch (this) {
    BookingStatus.scheduled => BookingStatus.enRoute,
    BookingStatus.enRoute => BookingStatus.arrived,
    BookingStatus.arrived => BookingStatus.onTrip,
    BookingStatus.onTrip => BookingStatus.completed,
    BookingStatus.completed ||
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => null,
  };

  /// The status of the booking itself (dot + label): a scheduled ride is
  /// accepted; a rescheduled one was replaced, so it shows as cancelled. The
  /// driver's own answer comes first: use `Ride.tripStatus`.
  TripStatus get tripStatus => switch (this) {
    BookingStatus.scheduled => TripStatus.accepted,
    BookingStatus.enRoute => TripStatus.enRoute,
    BookingStatus.arrived => TripStatus.arrived,
    BookingStatus.onTrip => TripStatus.onTrip,
    BookingStatus.completed => TripStatus.completed,
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => TripStatus.cancelled,
  };
}

extension BookingStatusX on BookingStatus {
  /// The Active Ride button that moves a ride to this status.
  String stepLabel(AppLocalizations l10n) => switch (this) {
    BookingStatus.enRoute => l10n.kEnroute,
    BookingStatus.arrived => l10n.kArrived,
    BookingStatus.onTrip => l10n.kStartTrip,
    BookingStatus.completed => l10n.kCompleteTrip,
    BookingStatus.scheduled ||
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => l10n.kContinue,
  };

  /// The toast after the ride moves to this status, when the server sends
  /// no readable message.
  String stepDoneMessage(AppLocalizations l10n) => switch (this) {
    BookingStatus.enRoute => l10n.kRideEnRouteDone,
    BookingStatus.arrived => l10n.kRideArrivedDone,
    BookingStatus.onTrip => l10n.kRideStartedDone,
    BookingStatus.completed => l10n.kRideCompletedDone,
    BookingStatus.scheduled ||
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => l10n.kRideUpdated,
  };
}
