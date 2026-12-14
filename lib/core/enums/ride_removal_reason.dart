import '../localization/l10n/app_localizations.dart';
import 'push_notification_type.dart';

/// Why one of the driver's rides left them (from a push).
enum RideRemovalReason {
  /// The customer, admin or system cancelled it (`rideCancelledToDriver`).
  cancelled,

  /// The admin gave it to another driver (`rideCancelledToAdmin`).
  reassigned,

  /// The driver can't see it any more, or the server refused the answer on
  /// an open offer without saying why.
  unavailable,

  /// Another driver accepted the offer first (`taken` / `OFFER_TAKEN`).
  taken,

  /// The offer time ran out (`expired` / `OFFER_EXPIRED`).
  expired,

  /// The ride was cancelled or an admin assigned it (`withdrawn` /
  /// `OFFER_WITHDRAWN`).
  withdrawn;

  /// A `rideOfferClosed` push's `reason`; null when unknown.
  static RideRemovalReason? fromOfferClosed(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'taken' => taken,
        'expired' => expired,
        'withdrawn' => withdrawn,
        _ => null,
      };

  /// The `code` of a 409 on the driver's answer to an offer; null when
  /// unknown.
  static RideRemovalReason? fromOfferCode(String? code) =>
      switch (code?.trim().toUpperCase()) {
        'OFFER_TAKEN' => taken,
        'OFFER_EXPIRED' => expired,
        'OFFER_WITHDRAWN' => withdrawn,
        _ => null,
      };

  /// The reason a removal push gives; null for any other push (and for
  /// `rideOfferClosed`, whose reason is in its data: [fromOfferClosed]).
  static RideRemovalReason? fromPush(PushNotificationType type) =>
      switch (type) {
        PushNotificationType.rideCancelledToDriver => cancelled,
        PushNotificationType.rideCancelledToAdmin => reassigned,
        _ => null,
      };
}

extension RideRemovalReasonX on RideRemovalReason {
  /// The toast when the ride on screen goes away.
  String message(AppLocalizations l10n) => switch (this) {
    RideRemovalReason.cancelled => l10n.kRideCancelledNotice,
    RideRemovalReason.reassigned => l10n.kRideReassignedNotice,
    RideRemovalReason.unavailable ||
    RideRemovalReason.withdrawn => l10n.kRideUnavailableNotice,
    RideRemovalReason.taken => l10n.kRideOfferTakenNotice,
    RideRemovalReason.expired => l10n.kRideOfferExpiredNotice,
  };
}
