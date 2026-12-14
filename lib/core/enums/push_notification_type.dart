/// The `type` of a driver push (FCM `data.type`); anything else is
/// [other]. The driver gets no push for its own actions (accept, reject,
/// steps); those update from the API answer.
enum PushNotificationType {
  /// A ride offer (`offerExpiresAt` set) or an admin assignment (none).
  driverAssigned,

  /// The customer, admin or system cancelled a ride this driver held.
  rideCancelledToDriver,

  /// Despite the name: the admin gave this driver's ride to another driver
  /// (`assigned` = this driver's previous answer). Treated as a cancel.
  rideCancelledToAdmin,

  /// Silent, data only: an offer this driver was shown is closed (`reason`:
  /// `taken`, `expired` or `withdrawn`). Not sent to the driver who got it.
  rideOfferClosed,

  /// The customer extended an hourly ride (`extendedHours`).
  rideHoursExtended,

  /// The customer changed the destination (`destName`).
  rideDestUpdated,

  /// The customer sent a chat message.
  newMessage,

  /// A type the app doesn't know yet, or none: title and body only.
  other;

  /// Parses `driverAssigned` / `driver_assigned` (any case); unknown →
  /// [other].
  static PushNotificationType fromName(String? value) {
    final key = (value ?? '').toLowerCase().replaceAll('_', '');
    return _byKey[key] ?? other;
  }

  static final Map<String, PushNotificationType> _byKey = {
    for (final type in values) type.name.toLowerCase(): type,
  };

  /// The ride changed or is new: screens showing it reload it.
  bool get isRideChange => switch (this) {
    driverAssigned || rideHoursExtended || rideDestUpdated => true,
    _ => false,
  };

  /// The ride is no longer this driver's: screens drop it, no reload.
  bool get isRideRemoval =>
      this == rideCancelledToDriver ||
      this == rideCancelledToAdmin ||
      this == rideOfferClosed;

  /// Any push about one of the driver's rides.
  bool get isRideUpdate => isRideChange || isRideRemoval;
}
