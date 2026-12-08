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

  /// The status shown on the driver's own ride (dot + label): a scheduled
  /// ride is already assigned to them; a rescheduled one was replaced, so it
  /// shows as cancelled.
  TripStatus get tripStatus => switch (this) {
    BookingStatus.scheduled => TripStatus.driverAssigned,
    BookingStatus.enRoute => TripStatus.driverEnRoute,
    BookingStatus.arrived => TripStatus.driverArrived,
    BookingStatus.onTrip => TripStatus.onTrip,
    BookingStatus.completed => TripStatus.completed,
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => TripStatus.cancelled,
  };
}
