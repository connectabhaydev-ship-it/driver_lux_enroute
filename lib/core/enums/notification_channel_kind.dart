import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../localization/l10n/app_localizations.dart';

/// One Android notification channel / iOS thread per kind of push.
/// Android settings and iOS presentation: [NotificationChannelKindX].
enum NotificationChannelKind {
  /// Ride updates (driver assigned, arrived, trip started / completed …).
  bookings('bookings_v2'),

  /// Everything else (account, offers, announcements).
  general('general_v2');

  const NotificationChannelKind(this.androidId);

  /// Android channel ID. ⚠️ Android ignores later changes to an existing
  /// channel's importance or sound: bump the suffix (`_v2`) to change them.
  /// `general` must match `default_notification_channel_id` in
  /// `AndroidManifest.xml`.
  final String androidId;

  /// The channel for a push: ride pushes carry a `bookingId`.
  static NotificationChannelKind forBooking({required bool hasBooking}) =>
      hasBooking ? bookings : general;
}

/// Android channel and iOS presentation for [NotificationChannelKind].
extension NotificationChannelKindX on NotificationChannelKind {
  /// 📊 High → heads-up pop-up with sound; default → tray only, no pop-up.
  /// Pushes without a channel (e.g. console tests) land in `general`, the
  /// manifest's default, so they go to the tray silently.
  Importance get importance => switch (this) {
    NotificationChannelKind.bookings => Importance.high,
    NotificationChannelKind.general => Importance.defaultImportance,
  };

  Priority get priority => switch (this) {
    NotificationChannelKind.bookings => Priority.high,
    NotificationChannelKind.general => Priority.defaultPriority,
  };

  /// 🏷️ Name the user sees in the system notification settings.
  /// (Not `name`: that would hide `Enum.name` and log a closure.)
  String label(AppLocalizations l10n) => switch (this) {
    NotificationChannelKind.bookings => l10n.kNotificationChannelBookings,
    NotificationChannelKind.general => l10n.kNotificationChannelGeneral,
  };

  /// 📝 Explains the channel in the system notification settings.
  String description(AppLocalizations l10n) => switch (this) {
    NotificationChannelKind.bookings =>
      l10n.kNotificationChannelBookingsDescription,
    NotificationChannelKind.general =>
      l10n.kNotificationChannelGeneralDescription,
  };

  /// Creates the Android channel. Built only in the foreground, where
  /// translations are loaded: Android keeps the name it was created with.
  AndroidNotificationChannel androidChannel(AppLocalizations l10n) =>
      AndroidNotificationChannel(
        androidId,
        label(l10n),
        description: description(l10n),
        importance: importance,
        // No notification dot: the icon shows the server unread count
        // (`BaseAppBadgeService`).
        showBadge: false,
      );

  /// Groups this kind's notifications in the iOS Notification Center.
  String get iosThreadId => androidId;
}
