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

  /// "Messages" row | SettingsMenuTile | tap | added 2026-12-09
  static const messagesTile = ValueKey<String>(
    'settings_settings_messagesTile',
  );

  /// Unread chats count on "Messages" | ChatUnreadBadge | read | added 2026-12-09
  static const messagesUnreadBadge = ValueKey<String>(
    'settings_settings_messagesUnreadBadge',
  );

  /// "Change Password" row | SettingsMenuTile | tap | added 2026-12-08
  static const changePasswordTile = ValueKey<String>(
    'settings_settings_changePasswordTile',
  );

  /// "Disclaimer" row | SettingsMenuTile | tap | added 2026-12-08
  static const disclaimerTile = ValueKey<String>(
    'settings_settings_disclaimerTile',
  );

  /// "Terms and Conditions" row | SettingsMenuTile | tap | added 2026-12-08
  static const termsTile = ValueKey<String>('settings_settings_termsTile');

  /// "Privacy Policy" row | SettingsMenuTile | tap | added 2026-12-11
  static const privacyPolicyTile = ValueKey<String>(
    'settings_settings_privacyPolicyTile',
  );

  /// "Refund Policy" row | SettingsMenuTile | tap | added 2026-12-11
  static const refundPolicyTile = ValueKey<String>(
    'settings_settings_refundPolicyTile',
  );

  /// "Copyright" row | SettingsMenuTile | tap | added 2026-12-11
  static const copyrightTile = ValueKey<String>(
    'settings_settings_copyrightTile',
  );

  /// "Help" row | SettingsMenuTile | tap | added 2026-12-11
  static const helpTile = ValueKey<String>('settings_settings_helpTile');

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

  /// Driver photo (both modes) | AppAvatar | read | added 2026-12-08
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

  /// "Change" link in the email field (edit mode) | FieldSuffixLink | tap | added 2026-12-08
  static const editDriverDetailsEmailChangeButton = ValueKey<String>(
    'settings_editDriverDetails_emailChangeButton',
  );

  /// "Change" link in the phone field (edit mode) | FieldSuffixLink | tap | added 2026-12-08
  static const editDriverDetailsPhoneChangeButton = ValueKey<String>(
    'settings_editDriverDetails_phoneChangeButton',
  );

  // ── Screen: Change Contact Dialog | lib/features/settings/presentation/widgets/change_contact_dialog.dart

  /// Dialog root (change email / phone) | AppDialogFrame | wait | added 2026-12-08
  static const changeContactDialog = ValueKey<String>(
    'settings_changeContact_dialog',
  );

  /// Close (✕) button | AppCircleButton.close | tap | added 2026-12-08
  static const changeContactCloseButton = ValueKey<String>(
    'settings_changeContact_closeButton',
  );

  /// New email | EmailField | type | added 2026-12-08
  static const changeContactEmailField = ValueKey<String>(
    'settings_changeContact_emailField',
  );

  /// New phone number | PhoneField | type | added 2026-12-08
  static const changeContactPhoneField = ValueKey<String>(
    'settings_changeContact_phoneField',
  );

  /// "Send Code" (email / phone) | AppButton | tap | added 2026-12-08
  static const changeContactSendCodeButton = ValueKey<String>(
    'settings_changeContact_sendCodeButton',
  );

  /// Code sent to the new email / number | OtpField | type | added 2026-12-08
  static const changeContactOtpField = ValueKey<String>(
    'settings_changeContact_otpField',
  );

  /// "Verify" (saves the new email / number) | AppButton | tap | added 2026-12-08
  static const changeContactVerifyButton = ValueKey<String>(
    'settings_changeContact_verifyButton',
  );

  /// "Edit email" / "Edit number" (back to the value step) | AppTextLink | tap | added 2026-12-08
  static const changeContactEditNumberLink = ValueKey<String>(
    'settings_changeContact_editNumberLink',
  );

  // ── Screen: Change Password | lib/features/settings/presentation/screens/change_password_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const changePasswordPage = ValueKey<String>(
    'settings_changePassword_page',
  );

  /// Current password | PasswordField | type | added 2026-12-08
  static const changePasswordCurrentField = ValueKey<String>(
    'settings_changePassword_currentField',
  );

  /// Current password show / hide toggle | PressableContainer | tap | added 2026-12-08
  static const changePasswordCurrentToggle = ValueKey<String>(
    'settings_changePassword_currentToggle',
  );

  /// New password | PasswordField | type | added 2026-12-08
  static const changePasswordNewField = ValueKey<String>(
    'settings_changePassword_newField',
  );

  /// New password show / hide toggle | PressableContainer | tap | added 2026-12-08
  static const changePasswordNewToggle = ValueKey<String>(
    'settings_changePassword_newToggle',
  );

  /// Confirm new password | PasswordField | type | added 2026-12-08
  static const changePasswordConfirmField = ValueKey<String>(
    'settings_changePassword_confirmField',
  );

  /// Confirm new password show / hide toggle | PressableContainer | tap | added 2026-12-08
  static const changePasswordConfirmToggle = ValueKey<String>(
    'settings_changePassword_confirmToggle',
  );

  /// "Save Changes" | AppButton | tap | added 2026-12-08
  static const changePasswordSaveButton = ValueKey<String>(
    'settings_changePassword_saveButton',
  );
}
