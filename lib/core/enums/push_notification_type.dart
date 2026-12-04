/// The `type` of a customer push (FCM `data.type`); anything else is
/// [other].
enum PushNotificationType {
  newDriverAssignedYourRide,
  driverAccepted,
  driverCancelled,
  driverDeparted,
  driverArrived,
  waitingStart,
  rideStarted,
  rideHoursExtended,
  rideDestUpdated,
  rideCompletedPaymentSuccess,
  rideCompletedPaymentFailed,
  rideCancelledToUser,
  referralUsed,
  referralRedeemed,
  newMessage,

  /// A type the app doesn't know yet, or none.
  other;

  /// Parses `driverArrived` / `driver_arrived` (any case); unknown → [other].
  static PushNotificationType fromName(String? value) {
    final key = (value ?? '').toLowerCase().replaceAll('_', '');
    return _byKey[key] ?? other;
  }

  static final Map<String, PushNotificationType> _byKey = {
    for (final type in values) type.name.toLowerCase(): type,
  };

  /// The push says a booking changed (status, driver, time, route, payment):
  /// screens showing that booking reload it.
  bool get isBookingUpdate => switch (this) {
    referralUsed || referralRedeemed || newMessage || other => false,
    _ => true,
  };

  /// While the ride is live: tapping it opens the ride (tracking).
  bool get isRideProgress => switch (this) {
    newDriverAssignedYourRide ||
    driverAccepted ||
    driverCancelled ||
    driverDeparted ||
    driverArrived ||
    waitingStart ||
    rideStarted ||
    rideHoursExtended ||
    rideDestUpdated => true,
    _ => false,
  };
}
