import 'package:flutter/foundation.dart';

import '../enums/enums.dart';

/// Appium / `find.byKey` keys for the auth feature (`lib/features/auth`).
/// Every value starts with `auth_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class AuthWidgetKeys {
  const AuthWidgetKeys._();

  // ══ Feature: Auth

  // ── Screen: Welcome | lib/features/auth/presentation/screens/welcome_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const welcomePage = ValueKey<String>('auth_welcome_page');

  /// Tagline under the logo | Text | read | added 2026-12-04
  static const welcomeTaglineText = ValueKey<String>(
    'auth_welcome_taglineText',
  );

  /// "Continue with email" | AppButton | tap | added 2026-12-04
  static const welcomeEmailButton = ValueKey<String>(
    'auth_welcome_emailButton',
  );

  /// "Continue with Apple" | AppButton | tap | added 2026-12-04
  static const welcomeAppleButton = ValueKey<String>(
    'auth_welcome_appleButton',
  );

  /// "Continue with Google" | AppButton | tap | added 2026-12-04
  static const welcomeGoogleButton = ValueKey<String>(
    'auth_welcome_googleButton',
  );

  /// "Sign Up" link | AppTextLink | tap | added 2026-12-04
  static const welcomeSignUpLink = ValueKey<String>('auth_welcome_signUpLink');

  // ── Screen: Login | lib/features/auth/presentation/screens/login_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const loginPage = ValueKey<String>('auth_login_page');

  /// Email | EmailField | type | added 2026-12-04
  static const loginEmailField = ValueKey<String>('auth_login_emailField');

  /// Password | PasswordField | type | added 2026-12-04
  static const loginPasswordField = ValueKey<String>(
    'auth_login_passwordField',
  );

  /// "Forgot password?" | AppTextLink | tap | added 2026-12-04
  static const loginForgotPasswordLink = ValueKey<String>(
    'auth_login_forgotPasswordLink',
  );

  /// "Login" | AppButton | tap | added 2026-12-04
  static const loginButton = ValueKey<String>('auth_login_loginButton');

  /// "Sign Up" link | AppTextLink | tap | added 2026-12-04
  static const loginSignUpLink = ValueKey<String>('auth_login_signUpLink');

  /// "Terms and Conditions" | AppTextLink | tap | added 2026-12-04
  static const termsLink = ValueKey<String>('auth_legal_termsLink');

  /// "Privacy Policy" | AppTextLink | tap | added 2026-12-04
  static const privacyLink = ValueKey<String>('auth_legal_privacyLink');

  // ── Screen: Sign up | lib/features/auth/presentation/screens/sign_up_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const signUpPage = ValueKey<String>('auth_signUp_page');

  /// Profile photo (edit badge: CommonWidgetKeys.avatarEditButton) | AppAvatar | read | added 2026-12-08
  static const signUpPhotoImage = ValueKey<String>('auth_signUp_photoImage');

  /// Missing photo error | Text | read | added 2026-12-12
  static const signUpPhotoErrorText = ValueKey<String>(
    'auth_signUp_photoErrorText',
  );

  /// Full name | CustomFormField | type | added 2026-12-04
  static const signUpFullNameField = ValueKey<String>(
    'auth_signUp_fullNameField',
  );

  /// Email | EmailField | type | added 2026-12-04
  static const signUpEmailField = ValueKey<String>('auth_signUp_emailField');

  /// Phone number | PhoneField | type | added 2026-12-04
  static const signUpPhoneField = ValueKey<String>('auth_signUp_phoneField');

  /// Password | PasswordField | type | added 2026-12-04
  static const signUpPasswordField = ValueKey<String>(
    'auth_signUp_passwordField',
  );

  /// Accept terms | AppCheckbox | tap | added 2026-12-04
  static const signUpTermsCheckbox = ValueKey<String>(
    'auth_signUp_termsCheckbox',
  );

  /// "Terms and Conditions" link in the checkbox label | Text | tap | added 2026-12-21
  static const signUpTermsLink = ValueKey<String>('auth_signUp_termsLink');

  /// "Privacy Policy" link in the checkbox label | Text | tap | added 2026-12-21
  static const signUpPrivacyLink = ValueKey<String>('auth_signUp_privacyLink');

  /// Terms not accepted error | Text | read | added 2026-12-12
  static const signUpTermsErrorText = ValueKey<String>(
    'auth_signUp_termsErrorText',
  );

  /// "Create Account" | AppButton | tap | added 2026-12-04
  static const signUpCreateAccountButton = ValueKey<String>(
    'auth_signUp_createAccountButton',
  );

  /// "Log in" link | AppTextLink | tap | added 2026-12-04
  static const signUpLoginLink = ValueKey<String>('auth_signUp_loginLink');

  // ── Screen: Verify code (sign-up + reset) | lib/features/auth/presentation/screens/verify_otp_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const verifyOtpPage = ValueKey<String>('auth_verifyOtp_page');

  /// "Verify" | AppButton | tap | added 2026-12-04
  static const verifyOtpVerifyButton = ValueKey<String>(
    'auth_verifyOtp_verifyButton',
  );

  /// "Change email" / "Change phone number" | AppTextLink | tap | added 2026-12-04
  static const verifyOtpChangeLink = ValueKey<String>(
    'auth_verifyOtp_changeLink',
  );

  // ── Screen: Forgot password | lib/features/auth/presentation/screens/forgot_password_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const forgotPasswordPage = ValueKey<String>(
    'auth_forgotPassword_page',
  );

  /// Phone number | PhoneField | type | added 2026-12-02, renamed from auth_forgotPassword_emailField
  static const forgotPasswordPhoneField = ValueKey<String>(
    'auth_forgotPassword_phoneField',
  );

  /// "Send Verification Code" | AppButton | tap | added 2026-12-04
  static const forgotPasswordSendButton = ValueKey<String>(
    'auth_forgotPassword_sendButton',
  );

  // ── Screen: Reset password | lib/features/auth/presentation/screens/reset_password_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const resetPasswordPage = ValueKey<String>('auth_resetPassword_page');

  /// New password | PasswordField | type | added 2026-12-04
  static const resetPasswordField = ValueKey<String>(
    'auth_resetPassword_passwordField',
  );

  /// New password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const resetPasswordToggle = ValueKey<String>(
    'auth_resetPassword_passwordToggle',
  );

  /// Confirm password | PasswordField.confirm | type | added 2026-12-04
  static const resetPasswordConfirmField = ValueKey<String>(
    'auth_resetPassword_confirmField',
  );

  /// Confirm password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const resetPasswordConfirmToggle = ValueKey<String>(
    'auth_resetPassword_confirmToggle',
  );

  /// "Reset Password" | AppButton | tap | added 2026-12-04
  static const resetPasswordButton = ValueKey<String>(
    'auth_resetPassword_resetButton',
  );

  // ── Screen: Vehicle details (sign-up step 3) | lib/features/auth/presentation/screens/vehicle_details_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const vehicleDetailsPage = ValueKey<String>(
    'auth_vehicleDetails_page',
  );

  /// Vehicle type | AppSelectField | tap | added 2026-12-04
  static const vehicleDetailsVehicleTypeField = ValueKey<String>(
    'auth_vehicleDetails_vehicleTypeField',
  );

  /// Vehicle type option in the sheet (sedan / suv / businessSuv / firstClass) | AppOptionSheet row | tap | added 2026-12-04
  static ValueKey<String> vehicleDetailsVehicleTypeOption(VehicleType type) =>
      ValueKey<String>('auth_vehicleDetails_vehicleTypeOption_${type.name}');

  /// Vehicle make | CustomFormField | type | added 2026-12-04
  static const vehicleDetailsVehicleMakeField = ValueKey<String>(
    'auth_vehicleDetails_vehicleMakeField',
  );

  /// Vehicle name (model) | CustomFormField | type | added 2026-12-08
  static const vehicleDetailsVehicleNameField = ValueKey<String>(
    'auth_vehicleDetails_vehicleNameField',
  );

  /// Image card per document (vehicleImage / drivingLicense / vehicleRegistrationImage / insuranceImage / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | AppImageUploadTile | tap | added 2026-12-04
  static ValueKey<String> vehicleDetailsDocumentTile(DriverDocument document) =>
      ValueKey<String>('auth_vehicleDetails_documentTile_${document.name}');

  /// Missing image error under a required card (drivingLicense / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | Text | read | added 2026-12-29
  static ValueKey<String> vehicleDetailsDocumentErrorText(
    DriverDocument document,
  ) => ValueKey<String>(
    'auth_vehicleDetails_documentErrorText_${document.name}',
  );

  /// Remove button on a filled image card, shown after tapping it (same documents as the card) | PressableContainer | tap | added 2026-12-08
  static ValueKey<String> vehicleDetailsDocumentDeleteButton(
    DriverDocument document,
  ) => ValueKey<String>(
    'auth_vehicleDetails_documentDeleteButton_${document.name}',
  );

  /// Expiry date per document (drivingLicense / vehicleRegistrationImage / insuranceImage) | AppSelectField | tap | added 2026-12-08
  static ValueKey<String> vehicleDetailsExpiryField(DriverDocument document) =>
      ValueKey<String>('auth_vehicleDetails_expiryField_${document.name}');

  /// "I have an airport permit" | AppCheckbox | tap | added 2026-12-08
  static const vehicleDetailsAirportPermitCheckbox = ValueKey<String>(
    'auth_vehicleDetails_airportPermitCheckbox',
  );

  /// VIN number | CustomFormField | type | added 2026-12-08
  static const vehicleDetailsRegistrationNumberField = ValueKey<String>(
    'auth_vehicleDetails_registrationNumberField',
  );

  /// Plate number | CustomFormField | type | added 2026-12-04
  static const vehicleDetailsPlateNumberField = ValueKey<String>(
    'auth_vehicleDetails_plateNumberField',
  );

  /// "Continue" | AppButton | tap | added 2026-12-04
  static const vehicleDetailsContinueButton = ValueKey<String>(
    'auth_vehicleDetails_continueButton',
  );

  /// "Save Changes" (Settings → Vehicle Details) | AppButton | tap | added 2026-12-08
  static const vehicleDetailsSaveButton = ValueKey<String>(
    'auth_vehicleDetails_saveButton',
  );

  // ── Screen: Sign-up completed | lib/features/auth/presentation/screens/sign_up_completed_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-04
  static const signUpCompletedPage = ValueKey<String>(
    'auth_signUpCompleted_page',
  );

  /// "Sign up completed successfully" | Text | read | added 2026-12-04
  static const signUpCompletedTitleText = ValueKey<String>(
    'auth_signUpCompleted_titleText',
  );

  /// Pending-review message | Text | read | added 2026-12-04
  static const signUpCompletedMessageText = ValueKey<String>(
    'auth_signUpCompleted_messageText',
  );

  /// "Back to login" | AppButton | tap | added 2026-12-04
  static const signUpCompletedGoHomeButton = ValueKey<String>(
    'auth_signUpCompleted_goHomeButton',
  );
}
