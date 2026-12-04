import '../utils/enum_utils.dart';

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
}
