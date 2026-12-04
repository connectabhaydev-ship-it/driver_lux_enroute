/// Which bookings `GET /api/booking` returns (`time`): `past` = completed /
/// cancelled / rescheduled, `future` = scheduled, `present` = enRoute /
/// arrived / onTrip.
enum BookingTimeFilter {
  past,
  future,
  present,
  presentAndFuture;

  /// The API value (`time` query parameter).
  String get apiKey => name;
}
