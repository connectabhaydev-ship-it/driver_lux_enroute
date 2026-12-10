/// Links the shared driver location to the ride being driven. Implemented
/// by `DriverLocationPublisher`; resolve with `getIt<BaseLocationSharing>()`.
abstract interface class BaseLocationSharing {
  /// The driver's active booking (`''` when none): sent with each fix, and
  /// a ride shares the location more often.
  String get bookingId;
  set bookingId(String id);
}
