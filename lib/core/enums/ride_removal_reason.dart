import '../localization/l10n/app_localizations.dart';
import 'push_notification_type.dart';

/// Why one of the driver's rides left them (from a push).
enum RideRemovalReason {
  /// The customer, admin or system cancelled it (`rideCancelledToDriver`).
  cancelled,

  /// The admin gave it to another driver (`rideCancelledToAdmin`).
  reassigned,

  /// The driver can't see it any more (an offer another driver took).
  unavailable;

  /// The reason a removal push gives; null for any other push.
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
    RideRemovalReason.unavailable => l10n.kRideUnavailableNotice,
  };
}
