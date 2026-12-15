import '../localization/l10n/app_localizations.dart';

/// The permissions a driver can't work without.
enum DriverPermission { location, notifications }

/// The wording of every dialog that asks for one, so it reads the same
/// wherever it is asked.
extension DriverPermissionX on DriverPermission {
  String title(AppLocalizations l10n) => switch (this) {
    DriverPermission.location => l10n.kTurnOnLocation,
    DriverPermission.notifications => l10n.kTurnOnNotifications,
  };

  /// What the driver gets from it, before the system prompt.
  String message(AppLocalizations l10n) => switch (this) {
    DriverPermission.location => l10n.kLocationRationaleMessage,
    DriverPermission.notifications => l10n.kNotificationRationaleMessage,
  };

  /// It is off and only the settings can turn it on.
  String settingsMessage(AppLocalizations l10n) => switch (this) {
    DriverPermission.location => l10n.kLocationPermissionMessage,
    DriverPermission.notifications => l10n.kNotificationPermissionMessage,
  };
}
