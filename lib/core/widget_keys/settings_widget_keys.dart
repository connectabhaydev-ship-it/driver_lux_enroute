import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the settings feature (`lib/features/settings`). Every value starts with `settings_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class SettingsWidgetKeys {
  const SettingsWidgetKeys._();

  // ══ Feature: Settings

  // ── Screen: Settings | lib/features/settings/presentation/screens/settings_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('settings_settings_page');

  /// Scrollable menu | SingleChildScrollView | swipe | added 2026-12-08
  static const scrollView = ValueKey<String>('settings_settings_scrollView');

  /// Driver photo | SettingsHeader | read | added 2026-12-08
  static const avatarImage = ValueKey<String>('settings_settings_avatarImage');

  /// Driver's full name | Text | read | added 2026-12-08
  static const nameText = ValueKey<String>('settings_settings_nameText');

  /// Driver's email | Text | read | added 2026-12-08
  static const emailText = ValueKey<String>('settings_settings_emailText');

  /// "Driver Details" row | SettingsMenuTile | tap | added 2026-12-08
  static const driverDetailsTile = ValueKey<String>(
    'settings_settings_driverDetailsTile',
  );

  /// "Vehicle Details" row | SettingsMenuTile | tap | added 2026-12-08
  static const vehicleDetailsTile = ValueKey<String>(
    'settings_settings_vehicleDetailsTile',
  );

  /// "Disclaimer" row | SettingsMenuTile | tap | added 2026-12-08
  static const disclaimerTile = ValueKey<String>(
    'settings_settings_disclaimerTile',
  );

  /// "Terms and Conditions" row | SettingsMenuTile | tap | added 2026-12-08
  static const termsTile = ValueKey<String>('settings_settings_termsTile');

  /// "Delete Account" row, opens the confirm dialog | SettingsMenuTile | tap | added 2026-12-08
  static const deleteAccountTile = ValueKey<String>(
    'settings_settings_deleteAccountTile',
  );

  /// "Logout" row, opens the confirm dialog | SettingsMenuTile | tap | added 2026-12-08
  static const logoutButton = ValueKey<String>(
    'settings_settings_logoutButton',
  );

  // ── Screen: Driver Details | lib/features/settings/presentation/screens/driver_details_screen.dart
  /// Page root (view mode) | Scaffold | wait | added 2026-12-08
  static const driverDetailsPage = ValueKey<String>(
    'settings_driverDetails_page',
  );

  /// "Edit" action (view mode) | AppTextLink | tap | added 2026-12-08
  static const driverDetailsEditButton = ValueKey<String>(
    'settings_driverDetails_editButton',
  );

  /// Driver photo (both modes) | DriverPhoto | read | added 2026-12-08
  static const driverDetailsPhotoImage = ValueKey<String>(
    'settings_driverDetails_photoImage',
  );

  /// Full name (both modes; editable in edit mode) | NameField | type | added 2026-12-08
  static const driverDetailsNameField = ValueKey<String>(
    'settings_driverDetails_nameField',
  );

  /// Email (both modes) | EmailField | read | added 2026-12-08
  static const driverDetailsEmailField = ValueKey<String>(
    'settings_driverDetails_emailField',
  );

  /// Phone number (both modes) | PhoneField | read | added 2026-12-08
  static const driverDetailsPhoneField = ValueKey<String>(
    'settings_driverDetails_phoneField',
  );

  /// Page root (edit mode) | Scaffold | wait | added 2026-12-08
  static const editDriverDetailsPage = ValueKey<String>(
    'settings_editDriverDetails_page',
  );

  /// "Save Changes" button (edit mode) | AppButton | tap | added 2026-12-08
  static const editDriverDetailsSaveButton = ValueKey<String>(
    'settings_editDriverDetails_saveButton',
  );
}
