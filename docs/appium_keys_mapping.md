# Appium Key Mapping

Generated 2026-12-08 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**153 keys** · 11 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

| Date | Change | Key | Feature | Screen | Widget (element) | Type | Action | Dart | File |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-08 | added | `auth_signUp_photoImage` | Auth | Sign up | Profile photo (edit badge: CommonWidgetKeys.avatarEditButton) | `AppAvatar` | read | `AuthWidgetKeys.signUpPhotoImage` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_vehicleNameField` | Auth | Vehicle details (sign-up step 3) | Vehicle name (model) | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsVehicleNameField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_documentDeleteButton_<name>` | Auth | Vehicle details (sign-up step 3) | Remove button on a filled image card, shown after tapping it (same documents as the card) | `PressableContainer` | tap | `AuthWidgetKeys.vehicleDetailsDocumentDeleteButton( DriverDocument document, )` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_expiryField_<name>` | Auth | Vehicle details (sign-up step 3) | Expiry date per document (drivingLicense / vehicleRegistrationImage / insuranceImage) | `AppSelectField` | tap | `AuthWidgetKeys.vehicleDetailsExpiryField(DriverDocument document)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_airportPermitCheckbox` | Auth | Vehicle details (sign-up step 3) | "I have an airport permit" | `AppCheckbox` | tap | `AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_registrationNumberField` | Auth | Vehicle details (sign-up step 3) | Vehicle registration number | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsRegistrationNumberField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_saveButton` | Auth | Vehicle details (sign-up step 3) | "Save Changes" (Settings → Vehicle Details) | `AppButton` | tap | `AuthWidgetKeys.vehicleDetailsSaveButton` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `dashboard_shell_page` | Dashboard | Dashboard shell | Page root | `Scaffold` | wait | `DashboardWidgetKeys.page` | `lib/features/dashboard/presentation/screens/dashboard_shell.dart` |
| 2026-12-08 | added | `earnings_earnings_page` | Earnings | Earnings | Page root | `Scaffold` | wait | `EarningsWidgetKeys.page` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_filterButton` | Earnings | Earnings | Filter action (opens the filter sheet) | `AppTextLink` | tap | `EarningsWidgetKeys.filterButton` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_scrollView` | Earnings | Earnings | Scrollable content | `CustomScrollView` | scroll | `EarningsWidgetKeys.scrollView` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_totalEarningsText` | Earnings | Earnings | Total earnings amount | `Text` | read | `EarningsWidgetKeys.totalEarningsText` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_latestTransactionsTitle` | Earnings | Earnings | "Latest Transactions" title (latest week with rides only) | `Text` | read | `EarningsWidgetKeys.latestTransactionsTitle` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_weekSummary` | Earnings | Earnings | Selected week and filter (opens the filter sheet) | `EarningsWeekSummary` | tap | `EarningsWidgetKeys.weekSummary` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_selectedWeekText` | Earnings | Earnings | Selected week's dates | `Text` | read | `EarningsWidgetKeys.selectedWeekText` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_selectedFilterText` | Earnings | Earnings | Applied status filter ("Filter: All") | `Text` | read | `EarningsWidgetKeys.selectedFilterText` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_weekStatusBadge` | Earnings | Earnings | Selected week's payout status (Paid / Pending) | `AppToneBadge` | read | `EarningsWidgetKeys.weekStatusBadge` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_emptyState` | Earnings | Earnings | No transactions yet | `AppEmptyState` | read | `EarningsWidgetKeys.emptyState` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_transactionCard_<id>` | Earnings | Earnings | Transaction card by booking id | `EarningsTransactionCard` | read | `EarningsWidgetKeys.transactionCard(String id)` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_transactionAmountText_<id>` | Earnings | Earnings | Transaction amount by booking id | `Text` | read | `EarningsWidgetKeys.transactionAmountText(String id)` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_filterSheet_sheet` | Earnings | Filter sheet | Sheet root | `EarningsFilterSheet` | wait | `EarningsWidgetKeys.filterSheet` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_clearFiltersButton` | Earnings | Filter sheet | "Clear filters" (only when a filter is applied) | `AppTextLink` | tap | `EarningsWidgetKeys.clearFiltersButton` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_weekList` | Earnings | Filter sheet | Week chips row (scrolls horizontally) | `SingleChildScrollView` | scroll | `EarningsWidgetKeys.weekList` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_weekChip_<week>` | Earnings | Filter sheet | Week chip by weekString | `AppChip` | tap | `EarningsWidgetKeys.weekChip(String week)` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_applyFiltersButton` | Earnings | Filter sheet | "Apply filters" | `AppButton` | tap | `EarningsWidgetKeys.applyFiltersButton` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_noWeeksText` | Earnings | Filter sheet | "No weeks yet" | `Text` | read | `EarningsWidgetKeys.noWeeksText` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `history_history_page` | History | History | Page root | `Scaffold` | wait | `HistoryWidgetKeys.page` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-08 | added | `rides_upcomingRides_page` | Rides | Upcoming Rides | Page root | `Scaffold` | wait | `RidesWidgetKeys.page` | `lib/features/rides/presentation/screens/upcoming_rides_screen.dart` |
| 2026-12-08 | added | `settings_settings_page` | Settings | Settings | Page root | `Scaffold` | wait | `SettingsWidgetKeys.page` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_scrollView` | Settings | Settings | Scrollable menu | `SingleChildScrollView` | swipe | `SettingsWidgetKeys.scrollView` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_avatarImage` | Settings | Settings | Driver photo | `SettingsHeader` | read | `SettingsWidgetKeys.avatarImage` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_nameText` | Settings | Settings | Driver's full name | `Text` | read | `SettingsWidgetKeys.nameText` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_emailText` | Settings | Settings | Driver's email | `Text` | read | `SettingsWidgetKeys.emailText` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_driverDetailsTile` | Settings | Settings | "Driver Details" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.driverDetailsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_vehicleDetailsTile` | Settings | Settings | "Vehicle Details" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.vehicleDetailsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_changePasswordTile` | Settings | Settings | "Change Password" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.changePasswordTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_disclaimerTile` | Settings | Settings | "Disclaimer" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.disclaimerTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_termsTile` | Settings | Settings | "Terms and Conditions" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.termsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_deleteAccountTile` | Settings | Settings | "Delete Account" row, opens the confirm dialog | `SettingsMenuTile` | tap | `SettingsWidgetKeys.deleteAccountTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_logoutButton` | Settings | Settings | "Logout" row, opens the confirm dialog | `SettingsMenuTile` | tap | `SettingsWidgetKeys.logoutButton` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_page` | Settings | Driver Details | Page root (view mode) | `Scaffold` | wait | `SettingsWidgetKeys.driverDetailsPage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_editButton` | Settings | Driver Details | "Edit" action (view mode) | `AppTextLink` | tap | `SettingsWidgetKeys.driverDetailsEditButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_photoImage` | Settings | Driver Details | Driver photo (both modes) | `AppAvatar` | read | `SettingsWidgetKeys.driverDetailsPhotoImage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_nameField` | Settings | Driver Details | Full name (both modes; editable in edit mode) | `NameField` | type | `SettingsWidgetKeys.driverDetailsNameField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_emailField` | Settings | Driver Details | Email (both modes) | `EmailField` | read | `SettingsWidgetKeys.driverDetailsEmailField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_phoneField` | Settings | Driver Details | Phone number (both modes) | `PhoneField` | read | `SettingsWidgetKeys.driverDetailsPhoneField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_page` | Settings | Driver Details | Page root (edit mode) | `Scaffold` | wait | `SettingsWidgetKeys.editDriverDetailsPage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_saveButton` | Settings | Driver Details | "Save Changes" button (edit mode) | `AppButton` | tap | `SettingsWidgetKeys.editDriverDetailsSaveButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_emailChangeButton` | Settings | Driver Details | "Change" link in the email field (edit mode) | `FieldSuffixLink` | tap | `SettingsWidgetKeys.editDriverDetailsEmailChangeButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_phoneChangeButton` | Settings | Driver Details | "Change" link in the phone field (edit mode) | `FieldSuffixLink` | tap | `SettingsWidgetKeys.editDriverDetailsPhoneChangeButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_changeContact_dialog` | Settings | Change Contact Dialog | Dialog root (change email / phone) | `AppDialogFrame` | wait | `SettingsWidgetKeys.changeContactDialog` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_closeButton` | Settings | Change Contact Dialog | Close (✕) button | `AppCircleButton.close` | tap | `SettingsWidgetKeys.changeContactCloseButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_emailField` | Settings | Change Contact Dialog | New email | `EmailField` | type | `SettingsWidgetKeys.changeContactEmailField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_phoneField` | Settings | Change Contact Dialog | New phone number | `PhoneField` | type | `SettingsWidgetKeys.changeContactPhoneField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_sendCodeButton` | Settings | Change Contact Dialog | "Send Code" (email / phone) | `AppButton` | tap | `SettingsWidgetKeys.changeContactSendCodeButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_otpField` | Settings | Change Contact Dialog | Code sent to the new email / number | `OtpField` | type | `SettingsWidgetKeys.changeContactOtpField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_verifyButton` | Settings | Change Contact Dialog | "Verify" (saves the new email / number) | `AppButton` | tap | `SettingsWidgetKeys.changeContactVerifyButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_editNumberLink` | Settings | Change Contact Dialog | "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `SettingsWidgetKeys.changeContactEditNumberLink` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changePassword_page` | Settings | Change Password | Page root | `Scaffold` | wait | `SettingsWidgetKeys.changePasswordPage` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_currentField` | Settings | Change Password | Current password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordCurrentField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_currentToggle` | Settings | Change Password | Current password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordCurrentToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_newField` | Settings | Change Password | New password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordNewField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_newToggle` | Settings | Change Password | New password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordNewToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_confirmField` | Settings | Change Password | Confirm new password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordConfirmField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_confirmToggle` | Settings | Change Password | Confirm new password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordConfirmToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_saveButton` | Settings | Change Password | "Save Changes" | `AppButton` | tap | `SettingsWidgetKeys.changePasswordSaveButton` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-04 | added | `auth_welcome_page` | Auth | Welcome | Page root | `Scaffold` | wait | `AuthWidgetKeys.welcomePage` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_taglineText` | Auth | Welcome | Tagline under the logo | `Text` | read | `AuthWidgetKeys.welcomeTaglineText` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_emailButton` | Auth | Welcome | "Continue with email" | `AppButton` | tap | `AuthWidgetKeys.welcomeEmailButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_appleButton` | Auth | Welcome | "Continue with Apple" | `AppButton` | tap | `AuthWidgetKeys.welcomeAppleButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_googleButton` | Auth | Welcome | "Continue with Google" | `AppButton` | tap | `AuthWidgetKeys.welcomeGoogleButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_signUpLink` | Auth | Welcome | "Sign Up" link | `AppTextLink` | tap | `AuthWidgetKeys.welcomeSignUpLink` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_login_page` | Auth | Login | Page root | `Scaffold` | wait | `AuthWidgetKeys.loginPage` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_emailField` | Auth | Login | Email | `EmailField` | type | `AuthWidgetKeys.loginEmailField` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_passwordField` | Auth | Login | Password | `PasswordField` | type | `AuthWidgetKeys.loginPasswordField` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_forgotPasswordLink` | Auth | Login | "Forgot password?" | `AppTextLink` | tap | `AuthWidgetKeys.loginForgotPasswordLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_loginButton` | Auth | Login | "Login" | `AppButton` | tap | `AuthWidgetKeys.loginButton` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_signUpLink` | Auth | Login | "Sign Up" link | `AppTextLink` | tap | `AuthWidgetKeys.loginSignUpLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_legal_termsLink` | Auth | Login | "Terms of Service" | `AppTextLink` | tap | `AuthWidgetKeys.termsLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_legal_privacyLink` | Auth | Login | "Privacy Policy" | `AppTextLink` | tap | `AuthWidgetKeys.privacyLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_signUp_page` | Auth | Sign up | Page root | `Scaffold` | wait | `AuthWidgetKeys.signUpPage` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_fullNameField` | Auth | Sign up | Full name | `CustomFormField` | type | `AuthWidgetKeys.signUpFullNameField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_emailField` | Auth | Sign up | Email | `EmailField` | type | `AuthWidgetKeys.signUpEmailField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_phoneField` | Auth | Sign up | Phone number | `PhoneField` | type | `AuthWidgetKeys.signUpPhoneField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_passwordField` | Auth | Sign up | Password | `PasswordField` | type | `AuthWidgetKeys.signUpPasswordField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_termsCheckbox` | Auth | Sign up | Accept terms | `AppCheckbox` | tap | `AuthWidgetKeys.signUpTermsCheckbox` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_createAccountButton` | Auth | Sign up | "Create Account" | `AppButton` | tap | `AuthWidgetKeys.signUpCreateAccountButton` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_loginLink` | Auth | Sign up | "Log in" link | `AppTextLink` | tap | `AuthWidgetKeys.signUpLoginLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_page` | Auth | Verify code (sign-up + reset) | Page root | `Scaffold` | wait | `AuthWidgetKeys.verifyOtpPage` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_verifyButton` | Auth | Verify code (sign-up + reset) | "Verify" | `AppButton` | tap | `AuthWidgetKeys.verifyOtpVerifyButton` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_changeLink` | Auth | Verify code (sign-up + reset) | "Change email" / "Change phone number" | `AppTextLink` | tap | `AuthWidgetKeys.verifyOtpChangeLink` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_forgotPassword_page` | Auth | Forgot password | Page root | `Scaffold` | wait | `AuthWidgetKeys.forgotPasswordPage` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-04 | added | `auth_forgotPassword_sendButton` | Auth | Forgot password | "Send Verification Code" | `AppButton` | tap | `AuthWidgetKeys.forgotPasswordSendButton` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_page` | Auth | Reset password | Page root | `Scaffold` | wait | `AuthWidgetKeys.resetPasswordPage` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_passwordField` | Auth | Reset password | New password | `PasswordField` | type | `AuthWidgetKeys.resetPasswordField` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_confirmField` | Auth | Reset password | Confirm password | `PasswordField.confirm` | type | `AuthWidgetKeys.resetPasswordConfirmField` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_resetButton` | Auth | Reset password | "Reset Password" | `AppButton` | tap | `AuthWidgetKeys.resetPasswordButton` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_page` | Auth | Vehicle details (sign-up step 3) | Page root | `Scaffold` | wait | `AuthWidgetKeys.vehicleDetailsPage` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleTypeField` | Auth | Vehicle details (sign-up step 3) | Vehicle type | `AppSelectField` | tap | `AuthWidgetKeys.vehicleDetailsVehicleTypeField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleTypeOption_<name>` | Auth | Vehicle details (sign-up step 3) | Vehicle type option in the sheet (sedan / suv / businessSuv / firstClass) | `AppOptionSheet row` | tap | `AuthWidgetKeys.vehicleDetailsVehicleTypeOption(VehicleType type)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleMakeField` | Auth | Vehicle details (sign-up step 3) | Vehicle make | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsVehicleMakeField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_documentTile_<name>` | Auth | Vehicle details (sign-up step 3) | Image card per document (vehicleImage / drivingLicense / vehicleRegistrationImage / insuranceImage / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | `AppImageUploadTile` | tap | `AuthWidgetKeys.vehicleDetailsDocumentTile(DriverDocument document)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_plateNumberField` | Auth | Vehicle details (sign-up step 3) | Plate number | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsPlateNumberField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_continueButton` | Auth | Vehicle details (sign-up step 3) | "Continue" | `AppButton` | tap | `AuthWidgetKeys.vehicleDetailsContinueButton` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_page` | Auth | Sign-up completed | Page root | `Scaffold` | wait | `AuthWidgetKeys.signUpCompletedPage` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_titleText` | Auth | Sign-up completed | "Sign up completed successfully" | `Text` | read | `AuthWidgetKeys.signUpCompletedTitleText` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_messageText` | Auth | Sign-up completed | Pending-review message | `Text` | read | `AuthWidgetKeys.signUpCompletedMessageText` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_goHomeButton` | Auth | Sign-up completed | "Back to login" | `AppButton` | tap | `AuthWidgetKeys.signUpCompletedGoHomeButton` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-03 | added | `common_map_focusButton` | Common | Map focus button | Centre the map on my location (default) | `MapFocusButton` | tap | `CommonWidgetKeys.mapFocusButton` | `lib/core/widgets/maps/map_focus_button.dart` |
| 2026-12-03 | added | `common_optionSheet_page` | Common | Option sheet | Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `CommonWidgetKeys.optionSheet` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_optionSheet_titleText` | Common | Option sheet | Sheet title | `Text` | read | `CommonWidgetKeys.optionSheetTitle` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_draggableSheet_page` | Common | Draggable sheet | Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `CommonWidgetKeys.draggableSheet` | `lib/core/widgets/bottom_sheets/app_draggable_sheet.dart` |
| 2026-12-03 | added | `common_updateAvailable_page` | Common | Update available | Update available dialog root | `AppDialog` | wait | `CommonWidgetKeys.updateAvailableDialog` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateNowButton` | Common | Update available | "Update Now" button | `AppButton` | tap | `CommonWidgetKeys.updateAvailableUpdateNowButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateLaterButton` | Common | Update available | "Update Later" link | `PressableContainer` | tap | `CommonWidgetKeys.updateAvailableUpdateLaterButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-02 | added | `common_moreMenu_moreButton` | Common | More menu | ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `CommonWidgetKeys.moreButton` | `lib/core/widgets/dropdowns/app_more_menu.dart` |
| 2026-12-02 | added | `common_dialog_secondaryButton` | Common | Confirmation dialog | Second button ("Choose from Gallery") | `AppButton` | tap | `CommonWidgetKeys.dialogSecondaryButton` | `lib/core/widgets/dialogs/app_dialog.dart` |
| 2026-12-02 | added | `common_loadingOverlay_page` | Common | Loading overlay | Blocking loading overlay | `AppLoadingOverlay` | wait | `CommonWidgetKeys.loadingOverlay` | `lib/core/widgets/dialogs/app_loading_overlay.dart` |
| 2026-12-02 | added | `common_calendar_monthText` | Common | Calendar | "July 2025" month title | `Text` | read | `CommonWidgetKeys.calendarMonthText` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_previousMonthButton` | Common | Calendar | ‹ previous month | `PressableContainer` | tap | `CommonWidgetKeys.calendarPreviousMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_nextMonthButton` | Common | Calendar | › next month | `PressableContainer` | tap | `CommonWidgetKeys.calendarNextMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_day_<yyyy-MM-dd>` | Common | Calendar | Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `CommonWidgetKeys.calendarDay(String id)` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_phoneField_countryCodeButton` | Common | Phone field | Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `CommonWidgetKeys.phoneFieldCountryCodeButton` | `lib/core/widgets/text_fields/phone_field.dart` |
| 2026-12-02 | added | `common_countryPicker_page` | Common | Country picker | Country picker sheet root | `Column` | wait | `CommonWidgetKeys.countryPickerSheet` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_searchField` | Common | Country picker | Search by name or dial code | `CustomFormField` | type | `CommonWidgetKeys.countryPickerSearchField` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_item_<isoCode>` | Common | Country picker | Country row by ISO code (e.g. US) | `PressableContainer` | tap | `CommonWidgetKeys.countryPickerItem(String isoCode)` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_imageSource_page` | Common | Image source picker | Image source dialog root | `AppDialog` | wait | `CommonWidgetKeys.imageSourceDialog` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_cameraTile` | Common | Image source picker | "Take Photo" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceCameraButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_galleryTile` | Common | Image source picker | "Choose from Gallery" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceGalleryButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | renamed from auth_forgotPassword_emailField | `auth_forgotPassword_phoneField` | Auth | Forgot password | Phone number | `PhoneField` | type | `AuthWidgetKeys.forgotPasswordPhoneField` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_passwordToggle` | Auth | Reset password | New password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_confirmToggle` | Auth | Reset password | Confirm password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordConfirmToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-01 | added | `common_toast_page` | Common | Toast | Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `CommonWidgetKeys.toast` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_titleText` | Common | Toast | Title (or the message when there is no title) | `Text` | read | `CommonWidgetKeys.toastTitle` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_messageText` | Common | Toast | Message under the title | `Text` | read | `CommonWidgetKeys.toastMessage` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_closeButton` | Common | Toast | Close (✕) | `IconButton` | tap | `CommonWidgetKeys.toastCloseButton` | `lib/core/widgets/status/app_toast.dart` |

## Common

### Avatar

`lib/core/widgets/avatar/app_avatar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Edit-photo badge | `PressableContainer` | tap | `common_avatar_editButton` | `CommonWidgetKeys.avatarEditButton` |

### Shared buttons

`lib/core/widgets/buttons/app_circle_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Back button (default; a screen with two passes its own) | `AppCircleButton.back` | tap | `common_shared_backButton` | `CommonWidgetKeys.backButton` |
| Close (✕) button of dialogs and sheets | `AppCircleButton.close` | tap | `common_shared_closeButton` | `CommonWidgetKeys.closeButton` |

### Map focus button

`lib/core/widgets/maps/map_focus_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Centre the map on my location (default) | `MapFocusButton` | tap | `common_map_focusButton` | `CommonWidgetKeys.mapFocusButton` |

### More menu

`lib/core/widgets/dropdowns/app_more_menu.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `common_moreMenu_moreButton` | `CommonWidgetKeys.moreButton` |

### Option sheet

`lib/core/widgets/bottom_sheets/app_option_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `common_optionSheet_page` | `CommonWidgetKeys.optionSheet` |
| Sheet title | `Text` | read | `common_optionSheet_titleText` | `CommonWidgetKeys.optionSheetTitle` |

### Draggable sheet

`lib/core/widgets/bottom_sheets/app_draggable_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `common_draggableSheet_page` | `CommonWidgetKeys.draggableSheet` |

### Toast

`lib/core/widgets/status/app_toast.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `common_toast_page` | `CommonWidgetKeys.toast` |
| Title (or the message when there is no title) | `Text` | read | `common_toast_titleText` | `CommonWidgetKeys.toastTitle` |
| Message under the title | `Text` | read | `common_toast_messageText` | `CommonWidgetKeys.toastMessage` |
| Close (✕) | `IconButton` | tap | `common_toast_closeButton` | `CommonWidgetKeys.toastCloseButton` |

### Confirmation dialog

`lib/core/widgets/dialogs/app_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog card root | `AppDialog` | wait | `common_dialog_page` | `CommonWidgetKeys.dialog` |
| Title | `Text` | read | `common_dialog_titleText` | `CommonWidgetKeys.dialogTitle` |
| Main action ("Yes, Cancel", "Logout") | `AppButton` | tap | `common_dialog_confirmButton` | `CommonWidgetKeys.dialogConfirmButton` |
| Secondary text action ("Cancel") | `PressableContainer` | tap | `common_dialog_cancelButton` | `CommonWidgetKeys.dialogCancelButton` |
| Second button ("Choose from Gallery") | `AppButton` | tap | `common_dialog_secondaryButton` | `CommonWidgetKeys.dialogSecondaryButton` |

### Bottom navigation

`lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Tab by id (the `AppNavItem.id`) | `AppBottomNavBar` | tap | `common_bottomNav_tab_<id>` | `CommonWidgetKeys.bottomNavTab(String id)` |

### Segmented control

`lib/core/widgets/segmented/app_segmented_control.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| One option ("Upcoming", "Past", "Pickup / Drop Off") by its id | `AppSegmentedControl` | tap | `common_segmentedControl_option_<id>` | `CommonWidgetKeys.segment(String id)` |

### Resend code timer

`lib/core/widgets/otp_fields/resend_code_timer.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Countdown text ("Resend code in 00:30") | `Text` | read | `common_resendTimer_countdownText` | `CommonWidgetKeys.resendCountdown` |
| "Resend code" link after the countdown | `AppTextLink` | tap | `common_resendTimer_resendButton` | `CommonWidgetKeys.resendCodeButton` |

### Password field

`lib/core/widgets/text_fields/password_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Show / hide password toggle | `PressableContainer` | tap | `common_passwordField_visibilityToggle` | `CommonWidgetKeys.passwordVisibilityToggle` |

### OTP field

`lib/core/widgets/otp_fields/otp_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Whole OTP input (type the full code) | `TextField` | type | `common_otpField_input` | `CommonWidgetKeys.otpInput` |

### Flavor banner (DEV / STAGING, every screen)

`lib/app/flavor_banner.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Flavor ribbon, top-right | `Banner` | read | `common_shared_flavorBanner` | `CommonWidgetKeys.flavorBanner` |

### Loading overlay

`lib/core/widgets/dialogs/app_loading_overlay.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Blocking loading overlay | `AppLoadingOverlay` | wait | `common_loadingOverlay_page` | `CommonWidgetKeys.loadingOverlay` |

### Calendar

`lib/core/widgets/calendar/app_calendar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| "July 2025" month title | `Text` | read | `common_calendar_monthText` | `CommonWidgetKeys.calendarMonthText` |
| ‹ previous month | `PressableContainer` | tap | `common_calendar_previousMonthButton` | `CommonWidgetKeys.calendarPreviousMonthButton` |
| › next month | `PressableContainer` | tap | `common_calendar_nextMonthButton` | `CommonWidgetKeys.calendarNextMonthButton` |
| Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `common_calendar_day_<yyyy-MM-dd>` | `CommonWidgetKeys.calendarDay(String id)` |

### Phone field

`lib/core/widgets/text_fields/phone_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `common_phoneField_countryCodeButton` | `CommonWidgetKeys.phoneFieldCountryCodeButton` |

### Country picker

`lib/core/widgets/bottom_sheets/country_picker_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country picker sheet root | `Column` | wait | `common_countryPicker_page` | `CommonWidgetKeys.countryPickerSheet` |
| Search by name or dial code | `CustomFormField` | type | `common_countryPicker_searchField` | `CommonWidgetKeys.countryPickerSearchField` |
| Country row by ISO code (e.g. US) | `PressableContainer` | tap | `common_countryPicker_item_<isoCode>` | `CommonWidgetKeys.countryPickerItem(String isoCode)` |

### Image source picker

`lib/core/widgets/dialogs/image_source_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Image source dialog root | `AppDialog` | wait | `common_imageSource_page` | `CommonWidgetKeys.imageSourceDialog` |
| "Take Photo" option | `AppButton` | tap | `common_imageSource_cameraTile` | `CommonWidgetKeys.imageSourceCameraButton` |
| "Choose from Gallery" option | `AppButton` | tap | `common_imageSource_galleryTile` | `CommonWidgetKeys.imageSourceGalleryButton` |

### Update available

`lib/core/widgets/dialogs/update_available_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Update available dialog root | `AppDialog` | wait | `common_updateAvailable_page` | `CommonWidgetKeys.updateAvailableDialog` |
| "Update Now" button | `AppButton` | tap | `common_updateAvailable_updateNowButton` | `CommonWidgetKeys.updateAvailableUpdateNowButton` |
| "Update Later" link | `PressableContainer` | tap | `common_updateAvailable_updateLaterButton` | `CommonWidgetKeys.updateAvailableUpdateLaterButton` |

## Auth

### Welcome

`lib/features/auth/presentation/screens/welcome_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_welcome_page` | `AuthWidgetKeys.welcomePage` |
| Tagline under the logo | `Text` | read | `auth_welcome_taglineText` | `AuthWidgetKeys.welcomeTaglineText` |
| "Continue with email" | `AppButton` | tap | `auth_welcome_emailButton` | `AuthWidgetKeys.welcomeEmailButton` |
| "Continue with Apple" | `AppButton` | tap | `auth_welcome_appleButton` | `AuthWidgetKeys.welcomeAppleButton` |
| "Continue with Google" | `AppButton` | tap | `auth_welcome_googleButton` | `AuthWidgetKeys.welcomeGoogleButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_welcome_signUpLink` | `AuthWidgetKeys.welcomeSignUpLink` |

### Login

`lib/features/auth/presentation/screens/login_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_login_page` | `AuthWidgetKeys.loginPage` |
| Email | `EmailField` | type | `auth_login_emailField` | `AuthWidgetKeys.loginEmailField` |
| Password | `PasswordField` | type | `auth_login_passwordField` | `AuthWidgetKeys.loginPasswordField` |
| "Forgot password?" | `AppTextLink` | tap | `auth_login_forgotPasswordLink` | `AuthWidgetKeys.loginForgotPasswordLink` |
| "Login" | `AppButton` | tap | `auth_login_loginButton` | `AuthWidgetKeys.loginButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_login_signUpLink` | `AuthWidgetKeys.loginSignUpLink` |
| "Terms of Service" | `AppTextLink` | tap | `auth_legal_termsLink` | `AuthWidgetKeys.termsLink` |
| "Privacy Policy" | `AppTextLink` | tap | `auth_legal_privacyLink` | `AuthWidgetKeys.privacyLink` |

### Sign up

`lib/features/auth/presentation/screens/sign_up_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_signUp_page` | `AuthWidgetKeys.signUpPage` |
| Profile photo (edit badge: CommonWidgetKeys.avatarEditButton) | `AppAvatar` | read | `auth_signUp_photoImage` | `AuthWidgetKeys.signUpPhotoImage` |
| Full name | `CustomFormField` | type | `auth_signUp_fullNameField` | `AuthWidgetKeys.signUpFullNameField` |
| Email | `EmailField` | type | `auth_signUp_emailField` | `AuthWidgetKeys.signUpEmailField` |
| Phone number | `PhoneField` | type | `auth_signUp_phoneField` | `AuthWidgetKeys.signUpPhoneField` |
| Password | `PasswordField` | type | `auth_signUp_passwordField` | `AuthWidgetKeys.signUpPasswordField` |
| Accept terms | `AppCheckbox` | tap | `auth_signUp_termsCheckbox` | `AuthWidgetKeys.signUpTermsCheckbox` |
| "Create Account" | `AppButton` | tap | `auth_signUp_createAccountButton` | `AuthWidgetKeys.signUpCreateAccountButton` |
| "Log in" link | `AppTextLink` | tap | `auth_signUp_loginLink` | `AuthWidgetKeys.signUpLoginLink` |

### Verify code (sign-up + reset)

`lib/features/auth/presentation/screens/verify_otp_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_verifyOtp_page` | `AuthWidgetKeys.verifyOtpPage` |
| "Verify" | `AppButton` | tap | `auth_verifyOtp_verifyButton` | `AuthWidgetKeys.verifyOtpVerifyButton` |
| "Change email" / "Change phone number" | `AppTextLink` | tap | `auth_verifyOtp_changeLink` | `AuthWidgetKeys.verifyOtpChangeLink` |

### Forgot password

`lib/features/auth/presentation/screens/forgot_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_forgotPassword_page` | `AuthWidgetKeys.forgotPasswordPage` |
| Phone number | `PhoneField` | type | `auth_forgotPassword_phoneField` | `AuthWidgetKeys.forgotPasswordPhoneField` |
| "Send Verification Code" | `AppButton` | tap | `auth_forgotPassword_sendButton` | `AuthWidgetKeys.forgotPasswordSendButton` |

### Reset password

`lib/features/auth/presentation/screens/reset_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_resetPassword_page` | `AuthWidgetKeys.resetPasswordPage` |
| New password | `PasswordField` | type | `auth_resetPassword_passwordField` | `AuthWidgetKeys.resetPasswordField` |
| New password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_passwordToggle` | `AuthWidgetKeys.resetPasswordToggle` |
| Confirm password | `PasswordField.confirm` | type | `auth_resetPassword_confirmField` | `AuthWidgetKeys.resetPasswordConfirmField` |
| Confirm password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_confirmToggle` | `AuthWidgetKeys.resetPasswordConfirmToggle` |
| "Reset Password" | `AppButton` | tap | `auth_resetPassword_resetButton` | `AuthWidgetKeys.resetPasswordButton` |

### Vehicle details (sign-up step 3)

`lib/features/auth/presentation/screens/vehicle_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_vehicleDetails_page` | `AuthWidgetKeys.vehicleDetailsPage` |
| Vehicle type | `AppSelectField` | tap | `auth_vehicleDetails_vehicleTypeField` | `AuthWidgetKeys.vehicleDetailsVehicleTypeField` |
| Vehicle type option in the sheet (sedan / suv / businessSuv / firstClass) | `AppOptionSheet row` | tap | `auth_vehicleDetails_vehicleTypeOption_<name>` | `AuthWidgetKeys.vehicleDetailsVehicleTypeOption(VehicleType type)` |
| Vehicle make | `CustomFormField` | type | `auth_vehicleDetails_vehicleMakeField` | `AuthWidgetKeys.vehicleDetailsVehicleMakeField` |
| Vehicle name (model) | `CustomFormField` | type | `auth_vehicleDetails_vehicleNameField` | `AuthWidgetKeys.vehicleDetailsVehicleNameField` |
| Image card per document (vehicleImage / drivingLicense / vehicleRegistrationImage / insuranceImage / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | `AppImageUploadTile` | tap | `auth_vehicleDetails_documentTile_<name>` | `AuthWidgetKeys.vehicleDetailsDocumentTile(DriverDocument document)` |
| Remove button on a filled image card, shown after tapping it (same documents as the card) | `PressableContainer` | tap | `auth_vehicleDetails_documentDeleteButton_<name>` | `AuthWidgetKeys.vehicleDetailsDocumentDeleteButton( DriverDocument document, )` |
| Expiry date per document (drivingLicense / vehicleRegistrationImage / insuranceImage) | `AppSelectField` | tap | `auth_vehicleDetails_expiryField_<name>` | `AuthWidgetKeys.vehicleDetailsExpiryField(DriverDocument document)` |
| "I have an airport permit" | `AppCheckbox` | tap | `auth_vehicleDetails_airportPermitCheckbox` | `AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox` |
| Vehicle registration number | `CustomFormField` | type | `auth_vehicleDetails_registrationNumberField` | `AuthWidgetKeys.vehicleDetailsRegistrationNumberField` |
| Plate number | `CustomFormField` | type | `auth_vehicleDetails_plateNumberField` | `AuthWidgetKeys.vehicleDetailsPlateNumberField` |
| "Continue" | `AppButton` | tap | `auth_vehicleDetails_continueButton` | `AuthWidgetKeys.vehicleDetailsContinueButton` |
| "Save Changes" (Settings → Vehicle Details) | `AppButton` | tap | `auth_vehicleDetails_saveButton` | `AuthWidgetKeys.vehicleDetailsSaveButton` |

### Sign-up completed

`lib/features/auth/presentation/screens/sign_up_completed_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_signUpCompleted_page` | `AuthWidgetKeys.signUpCompletedPage` |
| "Sign up completed successfully" | `Text` | read | `auth_signUpCompleted_titleText` | `AuthWidgetKeys.signUpCompletedTitleText` |
| Pending-review message | `Text` | read | `auth_signUpCompleted_messageText` | `AuthWidgetKeys.signUpCompletedMessageText` |
| "Back to login" | `AppButton` | tap | `auth_signUpCompleted_goHomeButton` | `AuthWidgetKeys.signUpCompletedGoHomeButton` |

## Dashboard

### Dashboard shell

`lib/features/dashboard/presentation/screens/dashboard_shell.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `dashboard_shell_page` | `DashboardWidgetKeys.page` |

## Earnings

### Earnings

`lib/features/earnings/presentation/screens/earnings_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `earnings_earnings_page` | `EarningsWidgetKeys.page` |
| Filter action (opens the filter sheet) | `AppTextLink` | tap | `earnings_earnings_filterButton` | `EarningsWidgetKeys.filterButton` |
| Scrollable content | `CustomScrollView` | scroll | `earnings_earnings_scrollView` | `EarningsWidgetKeys.scrollView` |
| Total earnings amount | `Text` | read | `earnings_earnings_totalEarningsText` | `EarningsWidgetKeys.totalEarningsText` |
| "Latest Transactions" title (latest week with rides only) | `Text` | read | `earnings_earnings_latestTransactionsTitle` | `EarningsWidgetKeys.latestTransactionsTitle` |
| Selected week and filter (opens the filter sheet) | `EarningsWeekSummary` | tap | `earnings_earnings_weekSummary` | `EarningsWidgetKeys.weekSummary` |
| Selected week's dates | `Text` | read | `earnings_earnings_selectedWeekText` | `EarningsWidgetKeys.selectedWeekText` |
| Applied status filter ("Filter: All") | `Text` | read | `earnings_earnings_selectedFilterText` | `EarningsWidgetKeys.selectedFilterText` |
| Selected week's payout status (Paid / Pending) | `AppToneBadge` | read | `earnings_earnings_weekStatusBadge` | `EarningsWidgetKeys.weekStatusBadge` |
| No transactions yet | `AppEmptyState` | read | `earnings_earnings_emptyState` | `EarningsWidgetKeys.emptyState` |
| Transaction card by booking id | `EarningsTransactionCard` | read | `earnings_earnings_transactionCard_<id>` | `EarningsWidgetKeys.transactionCard(String id)` |
| Transaction amount by booking id | `Text` | read | `earnings_earnings_transactionAmountText_<id>` | `EarningsWidgetKeys.transactionAmountText(String id)` |

### Filter sheet

`lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root | `EarningsFilterSheet` | wait | `earnings_filterSheet_sheet` | `EarningsWidgetKeys.filterSheet` |
| "Clear filters" (only when a filter is applied) | `AppTextLink` | tap | `earnings_filterSheet_clearFiltersButton` | `EarningsWidgetKeys.clearFiltersButton` |
| All / Pending / Paid status (options: `common_segmentedControl_option_<all | `pending` | paid>`) | AppSegmentedControl | tap | added 2026-12-08 | `earnings_filterSheet_statusSegmented` | `EarningsWidgetKeys.statusSegmented` |
| Week chips row (scrolls horizontally) | `SingleChildScrollView` | scroll | `earnings_filterSheet_weekList` | `EarningsWidgetKeys.weekList` |
| Week chip by weekString | `AppChip` | tap | `earnings_filterSheet_weekChip_<week>` | `EarningsWidgetKeys.weekChip(String week)` |
| "Apply filters" | `AppButton` | tap | `earnings_filterSheet_applyFiltersButton` | `EarningsWidgetKeys.applyFiltersButton` |
| "No weeks yet" | `Text` | read | `earnings_filterSheet_noWeeksText` | `EarningsWidgetKeys.noWeeksText` |

## History

### History

`lib/features/history/presentation/screens/history_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `history_history_page` | `HistoryWidgetKeys.page` |

## Rides

### Upcoming Rides

`lib/features/rides/presentation/screens/upcoming_rides_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_upcomingRides_page` | `RidesWidgetKeys.page` |

## Settings

### Settings

`lib/features/settings/presentation/screens/settings_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `settings_settings_page` | `SettingsWidgetKeys.page` |
| Scrollable menu | `SingleChildScrollView` | swipe | `settings_settings_scrollView` | `SettingsWidgetKeys.scrollView` |
| Driver photo | `SettingsHeader` | read | `settings_settings_avatarImage` | `SettingsWidgetKeys.avatarImage` |
| Driver's full name | `Text` | read | `settings_settings_nameText` | `SettingsWidgetKeys.nameText` |
| Driver's email | `Text` | read | `settings_settings_emailText` | `SettingsWidgetKeys.emailText` |
| "Driver Details" row | `SettingsMenuTile` | tap | `settings_settings_driverDetailsTile` | `SettingsWidgetKeys.driverDetailsTile` |
| "Vehicle Details" row | `SettingsMenuTile` | tap | `settings_settings_vehicleDetailsTile` | `SettingsWidgetKeys.vehicleDetailsTile` |
| "Change Password" row | `SettingsMenuTile` | tap | `settings_settings_changePasswordTile` | `SettingsWidgetKeys.changePasswordTile` |
| "Disclaimer" row | `SettingsMenuTile` | tap | `settings_settings_disclaimerTile` | `SettingsWidgetKeys.disclaimerTile` |
| "Terms and Conditions" row | `SettingsMenuTile` | tap | `settings_settings_termsTile` | `SettingsWidgetKeys.termsTile` |
| "Delete Account" row, opens the confirm dialog | `SettingsMenuTile` | tap | `settings_settings_deleteAccountTile` | `SettingsWidgetKeys.deleteAccountTile` |
| "Logout" row, opens the confirm dialog | `SettingsMenuTile` | tap | `settings_settings_logoutButton` | `SettingsWidgetKeys.logoutButton` |

### Driver Details

`lib/features/settings/presentation/screens/driver_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root (view mode) | `Scaffold` | wait | `settings_driverDetails_page` | `SettingsWidgetKeys.driverDetailsPage` |
| "Edit" action (view mode) | `AppTextLink` | tap | `settings_driverDetails_editButton` | `SettingsWidgetKeys.driverDetailsEditButton` |
| Driver photo (both modes) | `AppAvatar` | read | `settings_driverDetails_photoImage` | `SettingsWidgetKeys.driverDetailsPhotoImage` |
| Full name (both modes; editable in edit mode) | `NameField` | type | `settings_driverDetails_nameField` | `SettingsWidgetKeys.driverDetailsNameField` |
| Email (both modes) | `EmailField` | read | `settings_driverDetails_emailField` | `SettingsWidgetKeys.driverDetailsEmailField` |
| Phone number (both modes) | `PhoneField` | read | `settings_driverDetails_phoneField` | `SettingsWidgetKeys.driverDetailsPhoneField` |
| Page root (edit mode) | `Scaffold` | wait | `settings_editDriverDetails_page` | `SettingsWidgetKeys.editDriverDetailsPage` |
| "Save Changes" button (edit mode) | `AppButton` | tap | `settings_editDriverDetails_saveButton` | `SettingsWidgetKeys.editDriverDetailsSaveButton` |
| "Change" link in the email field (edit mode) | `FieldSuffixLink` | tap | `settings_editDriverDetails_emailChangeButton` | `SettingsWidgetKeys.editDriverDetailsEmailChangeButton` |
| "Change" link in the phone field (edit mode) | `FieldSuffixLink` | tap | `settings_editDriverDetails_phoneChangeButton` | `SettingsWidgetKeys.editDriverDetailsPhoneChangeButton` |

### Change Contact Dialog

`lib/features/settings/presentation/widgets/change_contact_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root (change email / phone) | `AppDialogFrame` | wait | `settings_changeContact_dialog` | `SettingsWidgetKeys.changeContactDialog` |
| Close (✕) button | `AppCircleButton.close` | tap | `settings_changeContact_closeButton` | `SettingsWidgetKeys.changeContactCloseButton` |
| New email | `EmailField` | type | `settings_changeContact_emailField` | `SettingsWidgetKeys.changeContactEmailField` |
| New phone number | `PhoneField` | type | `settings_changeContact_phoneField` | `SettingsWidgetKeys.changeContactPhoneField` |
| "Send Code" (email / phone) | `AppButton` | tap | `settings_changeContact_sendCodeButton` | `SettingsWidgetKeys.changeContactSendCodeButton` |
| Code sent to the new email / number | `OtpField` | type | `settings_changeContact_otpField` | `SettingsWidgetKeys.changeContactOtpField` |
| "Verify" (saves the new email / number) | `AppButton` | tap | `settings_changeContact_verifyButton` | `SettingsWidgetKeys.changeContactVerifyButton` |
| "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `settings_changeContact_editNumberLink` | `SettingsWidgetKeys.changeContactEditNumberLink` |

### Change Password

`lib/features/settings/presentation/screens/change_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `settings_changePassword_page` | `SettingsWidgetKeys.changePasswordPage` |
| Current password | `PasswordField` | type | `settings_changePassword_currentField` | `SettingsWidgetKeys.changePasswordCurrentField` |
| Current password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_currentToggle` | `SettingsWidgetKeys.changePasswordCurrentToggle` |
| New password | `PasswordField` | type | `settings_changePassword_newField` | `SettingsWidgetKeys.changePasswordNewField` |
| New password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_newToggle` | `SettingsWidgetKeys.changePasswordNewToggle` |
| Confirm new password | `PasswordField` | type | `settings_changePassword_confirmField` | `SettingsWidgetKeys.changePasswordConfirmField` |
| Confirm new password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_confirmToggle` | `SettingsWidgetKeys.changePasswordConfirmToggle` |
| "Save Changes" | `AppButton` | tap | `settings_changePassword_saveButton` | `SettingsWidgetKeys.changePasswordSaveButton` |

## Splash

### Splash

`lib/features/splash/presentation/screens/splash_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `splash_splash_page` | `SplashWidgetKeys.page` |
| Logo, read by screen readers as the app name | `Semantics` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |
