import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @kSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get kSomethingWentWrong;

  /// No description provided for @kYouAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get kYouAreOffline;

  /// No description provided for @kYouAreOnline.
  ///
  /// In en, this message translates to:
  /// **'You are back online'**
  String get kYouAreOnline;

  /// No description provided for @kSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get kSessionExpired;

  /// No description provided for @kCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get kCancel;

  /// No description provided for @kPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get kPleaseWait;

  /// No description provided for @kOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get kOpenSettings;

  /// No description provided for @kPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get kPermissionRequired;

  /// No description provided for @kUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get kUploadPhoto;

  /// No description provided for @kTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get kTakePhoto;

  /// No description provided for @kChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get kChooseFromGallery;

  /// No description provided for @kCropImage.
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get kCropImage;

  /// No description provided for @kCameraPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in Settings to take a photo.'**
  String get kCameraPermissionDescription;

  /// No description provided for @kPhotosPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Photo access is off. Allow it in Settings to choose a photo.'**
  String get kPhotosPermissionDescription;

  /// No description provided for @kPermissionRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'This permission is required to use this feature. Please enable it in settings.'**
  String get kPermissionRequiredDescription;

  /// No description provided for @kErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Please check your internet connection.'**
  String get kErrorTimeout;

  /// No description provided for @kErrorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get kErrorNoInternet;

  /// No description provided for @kErrorBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'The connection is not secure.'**
  String get kErrorBadCertificate;

  /// No description provided for @kErrorDataFormat.
  ///
  /// In en, this message translates to:
  /// **'Received data in an unexpected format.'**
  String get kErrorDataFormat;

  /// No description provided for @kErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is not responding ({statusCode}). Please try again in a moment.'**
  String kErrorServer(int statusCode);

  /// No description provided for @kErrorBadResponse.
  ///
  /// In en, this message translates to:
  /// **'Received an invalid response from the server ({statusCode}).'**
  String kErrorBadResponse(int statusCode);

  /// No description provided for @kFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get kFieldRequired;

  /// No description provided for @kEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get kEmailRequired;

  /// No description provided for @kInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get kInvalidEmail;

  /// No description provided for @kPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get kPasswordRequired;

  /// No description provided for @kInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters, include an uppercase letter, a number, and a special character'**
  String get kInvalidPassword;

  /// No description provided for @kConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get kConfirmPasswordRequired;

  /// No description provided for @kPasswordDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get kPasswordDoNotMatch;

  /// No description provided for @kNewPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'New password is required'**
  String get kNewPasswordRequired;

  /// No description provided for @kInvalidNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 8 characters, include an uppercase letter, a number, and a special character'**
  String get kInvalidNewPassword;

  /// No description provided for @kOldNewCannotBeSame.
  ///
  /// In en, this message translates to:
  /// **'New password cannot be the same as the old password'**
  String get kOldNewCannotBeSame;

  /// No description provided for @kNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get kNameRequired;

  /// No description provided for @kInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid name'**
  String get kInvalidName;

  /// No description provided for @kFirstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get kFirstNameRequired;

  /// No description provided for @kInvalidFirstName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid first name'**
  String get kInvalidFirstName;

  /// No description provided for @kLastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get kLastNameRequired;

  /// No description provided for @kInvalidLastName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid last name'**
  String get kInvalidLastName;

  /// No description provided for @kUsernameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Username cannot be empty'**
  String get kUsernameEmpty;

  /// No description provided for @kUsernameLengthError.
  ///
  /// In en, this message translates to:
  /// **'Username must be between 3 and 16 characters'**
  String get kUsernameLengthError;

  /// No description provided for @kUsernameInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Username can contain only letters, numbers, _ and -'**
  String get kUsernameInvalidChars;

  /// No description provided for @kMobileNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get kMobileNumberRequired;

  /// No description provided for @kInvalidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number must contain only digits and be 7 to 15 digits long'**
  String get kInvalidMobileNumber;

  /// No description provided for @kInvalidMobileForCountry.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid {country} phone number'**
  String kInvalidMobileForCountry(String country);

  /// No description provided for @kSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get kSelectCountry;

  /// No description provided for @kSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country or code'**
  String get kSearchCountry;

  /// No description provided for @kOtpRequired.
  ///
  /// In en, this message translates to:
  /// **'OTP is required'**
  String get kOtpRequired;

  /// No description provided for @kOtpWrongLength.
  ///
  /// In en, this message translates to:
  /// **'OTP must be {length} digits long'**
  String kOtpWrongLength(int length);

  /// No description provided for @kOtpDigitsOnly.
  ///
  /// In en, this message translates to:
  /// **'OTP must contain digits only'**
  String get kOtpDigitsOnly;

  /// No description provided for @kEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get kEmailAddress;

  /// No description provided for @kEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get kEnterYourEmail;

  /// No description provided for @kPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get kPassword;

  /// No description provided for @kEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get kEnterYourPassword;

  /// No description provided for @kShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get kShowPassword;

  /// No description provided for @kHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get kHidePassword;

  /// No description provided for @kConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get kConfirmPassword;

  /// No description provided for @kEnterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get kEnterConfirmPassword;

  /// No description provided for @kVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get kVerificationCode;

  /// No description provided for @kPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get kPhoneNumber;

  /// No description provided for @kEnterYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get kEnterYourPhone;

  /// No description provided for @kResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in'**
  String get kResendCodeIn;

  /// No description provided for @kResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get kResendCode;

  /// No description provided for @kEditPhoto.
  ///
  /// In en, this message translates to:
  /// **'Edit photo'**
  String get kEditPhoto;

  /// No description provided for @kWelcomeTitleStart.
  ///
  /// In en, this message translates to:
  /// **'Your ride,'**
  String get kWelcomeTitleStart;

  /// No description provided for @kWelcomeTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'planned ahead'**
  String get kWelcomeTitleAccent;

  /// No description provided for @kWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule your pickup at least 2 hours in advance.'**
  String get kWelcomeSubtitle;

  /// No description provided for @kContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get kContinueWithEmail;

  /// No description provided for @kContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get kContinueWithApple;

  /// No description provided for @kContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get kContinueWithGoogle;

  /// No description provided for @kOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get kOr;

  /// No description provided for @kOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get kOrContinueWith;

  /// No description provided for @kApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get kApple;

  /// No description provided for @kGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get kGoogle;

  /// No description provided for @kNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get kNoAccount;

  /// No description provided for @kSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get kSignUp;

  /// No description provided for @kHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get kHaveAccount;

  /// No description provided for @kLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get kLogIn;

  /// No description provided for @kComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get kComingSoon;

  /// No description provided for @kCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get kCouldNotOpenLink;

  /// No description provided for @kWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get kWelcomeBack;

  /// No description provided for @kSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start your next ride.'**
  String get kSignInSubtitle;

  /// No description provided for @kForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get kForgotPassword;

  /// No description provided for @kLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get kLogin;

  /// No description provided for @kTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get kTermsOfService;

  /// No description provided for @kPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get kPrivacyPolicy;

  /// No description provided for @kCreateYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get kCreateYourAccount;

  /// No description provided for @kCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A few details, then you\'re ready to drive.'**
  String get kCreateAccountSubtitle;

  /// No description provided for @kFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get kFullName;

  /// No description provided for @kEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get kEnterFullName;

  /// No description provided for @kAgreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy.'**
  String get kAgreeToTerms;

  /// No description provided for @kAcceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of Service and Privacy Policy.'**
  String get kAcceptTermsRequired;

  /// No description provided for @kCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get kCreateAccount;

  /// No description provided for @kVerifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get kVerifyYourEmail;

  /// No description provided for @kVerifyYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get kVerifyYourPhone;

  /// No description provided for @kEnterCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the {length}-digit code sent to {destination}'**
  String kEnterCodeSentTo(int length, String destination);

  /// No description provided for @kVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get kVerify;

  /// No description provided for @kChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get kChangeEmail;

  /// No description provided for @kChangePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get kChangePhoneNumber;

  /// No description provided for @kForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account phone number and we\'ll send you a verification code.'**
  String get kForgotPasswordSubtitle;

  /// No description provided for @kSendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get kSendVerificationCode;

  /// No description provided for @kSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get kSetNewPassword;

  /// No description provided for @kSetNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you haven\'t used before.'**
  String get kSetNewPasswordSubtitle;

  /// No description provided for @kResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get kResetPassword;

  /// No description provided for @kResetPasswordFootnote.
  ///
  /// In en, this message translates to:
  /// **'After resetting, sign in with your new password.'**
  String get kResetPasswordFootnote;

  /// No description provided for @kPasswordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset. Please sign in.'**
  String get kPasswordResetDone;

  /// No description provided for @kPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed.'**
  String get kPasswordChanged;

  /// No description provided for @kHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get kHome;

  /// No description provided for @kTripHistory.
  ///
  /// In en, this message translates to:
  /// **'Ride History'**
  String get kTripHistory;

  /// No description provided for @kEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get kEarnings;

  /// No description provided for @kTotalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get kTotalEarnings;

  /// No description provided for @kLatestTransactions.
  ///
  /// In en, this message translates to:
  /// **'Latest Transactions'**
  String get kLatestTransactions;

  /// No description provided for @kAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get kAll;

  /// No description provided for @kPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kPending;

  /// No description provided for @kPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get kPaid;

  /// No description provided for @kFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get kFilter;

  /// No description provided for @kClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get kClearFilters;

  /// No description provided for @kApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get kApplyFilters;

  /// No description provided for @kStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get kStatus;

  /// No description provided for @kWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get kWeek;

  /// Under the selected week on Earnings: the applied status filter (All / Pending / Paid).
  ///
  /// In en, this message translates to:
  /// **'Filter: {value}'**
  String kFilterValue(String value);

  /// No description provided for @kNoWeeks.
  ///
  /// In en, this message translates to:
  /// **'No weeks yet'**
  String get kNoWeeks;

  /// No description provided for @kNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get kNoTransactions;

  /// No description provided for @kNoTransactionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Your completed rides and what you earned on them will appear here.'**
  String get kNoTransactionsMessage;

  /// No description provided for @kSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get kSettings;

  /// No description provided for @kHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get kHistory;

  /// No description provided for @kUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get kUpcoming;

  /// No description provided for @kNoUpcomingRides.
  ///
  /// In en, this message translates to:
  /// **'No upcoming rides'**
  String get kNoUpcomingRides;

  /// No description provided for @kNoUpcomingRidesMessage.
  ///
  /// In en, this message translates to:
  /// **'Rides assigned to you will appear here.'**
  String get kNoUpcomingRidesMessage;

  /// No description provided for @kNoCompletedRides.
  ///
  /// In en, this message translates to:
  /// **'No completed rides'**
  String get kNoCompletedRides;

  /// No description provided for @kNoCompletedRidesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your completed rides will appear here.'**
  String get kNoCompletedRidesMessage;

  /// No description provided for @kNoCancelledRides.
  ///
  /// In en, this message translates to:
  /// **'No cancelled rides'**
  String get kNoCancelledRides;

  /// No description provided for @kNoCancelledRidesMessage.
  ///
  /// In en, this message translates to:
  /// **'Rides that were cancelled will appear here.'**
  String get kNoCancelledRidesMessage;

  /// No description provided for @kPickupCaption.
  ///
  /// In en, this message translates to:
  /// **'PICKUP'**
  String get kPickupCaption;

  /// No description provided for @kDropOffCaption.
  ///
  /// In en, this message translates to:
  /// **'DROP-OFF'**
  String get kDropOffCaption;

  /// No description provided for @kViewTripDetails.
  ///
  /// In en, this message translates to:
  /// **'View ride details'**
  String get kViewTripDetails;

  /// No description provided for @kTripAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get kTripAccepted;

  /// No description provided for @kTripEnRoute.
  ///
  /// In en, this message translates to:
  /// **'On the way to pickup'**
  String get kTripEnRoute;

  /// No description provided for @kTripArrived.
  ///
  /// In en, this message translates to:
  /// **'At pickup'**
  String get kTripArrived;

  /// No description provided for @kTripRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get kTripRejected;

  /// No description provided for @kTripOnTrip.
  ///
  /// In en, this message translates to:
  /// **'On trip'**
  String get kTripOnTrip;

  /// No description provided for @kTripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kTripCompleted;

  /// No description provided for @kTripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get kTripCancelled;

  /// No description provided for @kTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Ride Details'**
  String get kTripDetails;

  /// No description provided for @kCancelRide.
  ///
  /// In en, this message translates to:
  /// **'Cancel Ride'**
  String get kCancelRide;

  /// No description provided for @kCancelRideMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this ride?'**
  String get kCancelRideMessage;

  /// No description provided for @kYesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get kYesCancel;

  /// No description provided for @kCancelRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this scheduled ride?'**
  String get kCancelRideTitle;

  /// No description provided for @kCancelRideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review any cancellation fee before confirming.'**
  String get kCancelRideSubtitle;

  /// No description provided for @kKeepMyRide.
  ///
  /// In en, this message translates to:
  /// **'Keep my ride'**
  String get kKeepMyRide;

  /// No description provided for @kConfirmCancellation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cancellation'**
  String get kConfirmCancellation;

  /// No description provided for @kCancelledRide.
  ///
  /// In en, this message translates to:
  /// **'Cancelled Ride'**
  String get kCancelledRide;

  /// No description provided for @kRideWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'This ride was cancelled'**
  String get kRideWasCancelled;

  /// No description provided for @kNoCancellationCharge.
  ///
  /// In en, this message translates to:
  /// **'No cancellation charge'**
  String get kNoCancellationCharge;

  /// No description provided for @kBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get kBackToHome;

  /// No description provided for @kCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get kCopyright;

  /// No description provided for @kHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get kHelp;

  /// No description provided for @kRefundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get kRefundPolicy;

  /// No description provided for @kPageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get kPageLoadFailed;

  /// No description provided for @kPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get kPageNotFound;

  /// No description provided for @kPageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or is no longer available.'**
  String get kPageNotFoundMessage;

  /// No description provided for @kGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get kGoBack;

  /// No description provided for @kBackToPastRides.
  ///
  /// In en, this message translates to:
  /// **'Back to past rides'**
  String get kBackToPastRides;

  /// No description provided for @kViewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View Receipt'**
  String get kViewReceipt;

  /// No description provided for @kAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get kAmountPaid;

  /// No description provided for @kTripCaption.
  ///
  /// In en, this message translates to:
  /// **'TRIP'**
  String get kTripCaption;

  /// No description provided for @kRideFare.
  ///
  /// In en, this message translates to:
  /// **'Ride fare'**
  String get kRideFare;

  /// No description provided for @kTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get kTotalPaid;

  /// No description provided for @kReceiptHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help with this charge? Contact support from your ride details.'**
  String get kReceiptHelp;

  /// No description provided for @kBookRouteAgain.
  ///
  /// In en, this message translates to:
  /// **'Book this route again'**
  String get kBookRouteAgain;

  /// No description provided for @kDriverAssignmentPending.
  ///
  /// In en, this message translates to:
  /// **'Driver assignment pending'**
  String get kDriverAssignmentPending;

  /// No description provided for @kDriverAssignmentPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your request is received. We will notify you when a driver is assigned.'**
  String get kDriverAssignmentPendingMessage;

  /// No description provided for @kGetHelpWithRide.
  ///
  /// In en, this message translates to:
  /// **'Get help with this ride'**
  String get kGetHelpWithRide;

  /// No description provided for @kRideSupport.
  ///
  /// In en, this message translates to:
  /// **'Ride Support'**
  String get kRideSupport;

  /// No description provided for @kHowCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get kHowCanWeHelp;

  /// No description provided for @kSupportPickupOrDriver.
  ///
  /// In en, this message translates to:
  /// **'Pickup or driver issue'**
  String get kSupportPickupOrDriver;

  /// No description provided for @kSupportPickupOrDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Get help with your scheduled ride.'**
  String get kSupportPickupOrDriverHint;

  /// No description provided for @kSupportFarePayment.
  ///
  /// In en, this message translates to:
  /// **'Fare, payment or cancellation'**
  String get kSupportFarePayment;

  /// No description provided for @kSupportFarePaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Include the booking reference with your support request.'**
  String get kSupportFarePaymentHint;

  /// No description provided for @kBackToTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Back to ride details'**
  String get kBackToTripDetails;

  /// No description provided for @kMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get kMoreOptions;

  /// No description provided for @kTripDurationDistance.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min - {distance} Km'**
  String kTripDurationDistance(int minutes, String distance);

  /// No description provided for @kYourEarning.
  ///
  /// In en, this message translates to:
  /// **'Your earning'**
  String get kYourEarning;

  /// No description provided for @kTripDateTime.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String kTripDateTime(String date, String time);

  /// No description provided for @kProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get kProfile;

  /// No description provided for @kLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get kLogout;

  /// No description provided for @kPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get kPersonalDetails;

  /// No description provided for @kEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get kEdit;

  /// No description provided for @kEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get kEditProfile;

  /// No description provided for @kSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get kSaveChanges;

  /// No description provided for @kProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile has been updated.'**
  String get kProfileUpdated;

  /// No description provided for @kProfilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile photo has been updated.'**
  String get kProfilePhotoUpdated;

  /// No description provided for @kVehicleDetailsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle details have been updated.'**
  String get kVehicleDetailsUpdated;

  /// No description provided for @kAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get kAddAccount;

  /// No description provided for @kCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get kCardNumber;

  /// No description provided for @kCardNumberHint.
  ///
  /// In en, this message translates to:
  /// **'xxxx-xxxx-xxxx-xxxx'**
  String get kCardNumberHint;

  /// No description provided for @kCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Card Holder Name'**
  String get kCardHolderName;

  /// No description provided for @kEnterCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Enter Card Holder Name'**
  String get kEnterCardHolderName;

  /// No description provided for @kExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get kExpiryDate;

  /// No description provided for @kExpiryDateHint.
  ///
  /// In en, this message translates to:
  /// **'MM-YYYY'**
  String get kExpiryDateHint;

  /// No description provided for @kCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get kCvv;

  /// No description provided for @kCvvHint.
  ///
  /// In en, this message translates to:
  /// **'xxx'**
  String get kCvvHint;

  /// No description provided for @kCardNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Card number is required'**
  String get kCardNumberRequired;

  /// No description provided for @kInvalidCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid card number'**
  String get kInvalidCardNumber;

  /// No description provided for @kCardHolderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Card holder name is required'**
  String get kCardHolderNameRequired;

  /// No description provided for @kInvalidCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid card holder name'**
  String get kInvalidCardHolderName;

  /// No description provided for @kExpiryDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Expiry date is required'**
  String get kExpiryDateRequired;

  /// No description provided for @kInvalidExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Please enter the expiry date as MM-YYYY'**
  String get kInvalidExpiryDate;

  /// No description provided for @kCardExpired.
  ///
  /// In en, this message translates to:
  /// **'This card has expired'**
  String get kCardExpired;

  /// No description provided for @kCvvRequired.
  ///
  /// In en, this message translates to:
  /// **'CVV is required'**
  String get kCvvRequired;

  /// No description provided for @kInvalidCvv.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid CVV'**
  String get kInvalidCvv;

  /// No description provided for @kChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get kChangePassword;

  /// No description provided for @kCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get kCurrentPassword;

  /// No description provided for @kNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get kNewPassword;

  /// No description provided for @kConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get kConfirmNewPassword;

  /// No description provided for @kPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get kPayment;

  /// No description provided for @kAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get kAddCard;

  /// No description provided for @kNoSavedCards.
  ///
  /// In en, this message translates to:
  /// **'No Saved Cards'**
  String get kNoSavedCards;

  /// No description provided for @kNoSavedCardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a card to pay for your rides faster'**
  String get kNoSavedCardsMessage;

  /// No description provided for @kAddYourCard.
  ///
  /// In en, this message translates to:
  /// **'Add your card'**
  String get kAddYourCard;

  /// No description provided for @kCardSchemeVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get kCardSchemeVisa;

  /// No description provided for @kCardSchemeMastercard.
  ///
  /// In en, this message translates to:
  /// **'Mastercard'**
  String get kCardSchemeMastercard;

  /// No description provided for @kCardSchemeAmex.
  ///
  /// In en, this message translates to:
  /// **'American Express'**
  String get kCardSchemeAmex;

  /// No description provided for @kCardSchemeDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get kCardSchemeDiscover;

  /// No description provided for @kCardSchemeOther.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get kCardSchemeOther;

  /// No description provided for @kCardAdded.
  ///
  /// In en, this message translates to:
  /// **'Card added'**
  String get kCardAdded;

  /// No description provided for @kCardRemoved.
  ///
  /// In en, this message translates to:
  /// **'Card removed'**
  String get kCardRemoved;

  /// No description provided for @kRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get kRemove;

  /// No description provided for @kRemoveCard.
  ///
  /// In en, this message translates to:
  /// **'Remove card'**
  String get kRemoveCard;

  /// No description provided for @kRemoveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Card?'**
  String get kRemoveCardTitle;

  /// No description provided for @kRemoveCardMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this card?'**
  String get kRemoveCardMessage;

  /// No description provided for @kDefaultCard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get kDefaultCard;

  /// No description provided for @kSetAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get kSetAsDefault;

  /// No description provided for @kDefaultCardSet.
  ///
  /// In en, this message translates to:
  /// **'Default card updated'**
  String get kDefaultCardSet;

  /// No description provided for @kCardFundingCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get kCardFundingCredit;

  /// No description provided for @kCardFundingDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get kCardFundingDebit;

  /// No description provided for @kCardExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String kCardExpiresOn(String date);

  /// No description provided for @kCardExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String kCardExpiredOn(String date);

  /// No description provided for @kDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get kDeleteAccount;

  /// No description provided for @kDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get kDeleteAccountTitle;

  /// No description provided for @kDeleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account?'**
  String get kDeleteAccountMessage;

  /// No description provided for @kAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get kAccountDeleted;

  /// No description provided for @kLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaving Already?'**
  String get kLogoutTitle;

  /// No description provided for @kLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your account?'**
  String get kLogoutMessage;

  /// No description provided for @kDriverDetails.
  ///
  /// In en, this message translates to:
  /// **'Driver Details'**
  String get kDriverDetails;

  /// No description provided for @kDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get kDisclaimer;

  /// No description provided for @kTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get kTermsAndConditions;

  /// No description provided for @kGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get kGoodMorning;

  /// No description provided for @kGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get kGoodAfternoon;

  /// No description provided for @kGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get kGoodEvening;

  /// No description provided for @kGreetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String kGreetingWithName(String greeting, String name);

  /// No description provided for @kNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get kNotifications;

  /// No description provided for @kWhereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get kWhereTo;

  /// No description provided for @kEnterDropOffLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter DropOff Location'**
  String get kEnterDropOffLocation;

  /// No description provided for @kDropOffHintAirport.
  ///
  /// In en, this message translates to:
  /// **'Heading to the airport?'**
  String get kDropOffHintAirport;

  /// No description provided for @kDropOffHintHotel.
  ///
  /// In en, this message translates to:
  /// **'Back to your hotel?'**
  String get kDropOffHintHotel;

  /// No description provided for @kDropOffHintMeeting.
  ///
  /// In en, this message translates to:
  /// **'Off to a business meeting?'**
  String get kDropOffHintMeeting;

  /// No description provided for @kDropOffHintDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner reservation tonight?'**
  String get kDropOffHintDinner;

  /// No description provided for @kPickupDropOff.
  ///
  /// In en, this message translates to:
  /// **'Pickup / Drop Off'**
  String get kPickupDropOff;

  /// No description provided for @kOptionForHourly.
  ///
  /// In en, this message translates to:
  /// **'Option for Hourly'**
  String get kOptionForHourly;

  /// No description provided for @kEnterPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Pickup Location'**
  String get kEnterPickupLocation;

  /// No description provided for @kSelectHours.
  ///
  /// In en, this message translates to:
  /// **'Select Hours'**
  String get kSelectHours;

  /// No description provided for @kSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select Date & Time'**
  String get kSelectDateTime;

  /// No description provided for @kIncludingKidsBoosterSeat.
  ///
  /// In en, this message translates to:
  /// **'Including Kids booster seat'**
  String get kIncludingKidsBoosterSeat;

  /// No description provided for @kIsAirportPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Is it Airport Pickup Location'**
  String get kIsAirportPickupLocation;

  /// No description provided for @kEnterTerminalNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Terminal Number'**
  String get kEnterTerminalNumber;

  /// No description provided for @kEnterFlightNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Flight Number'**
  String get kEnterFlightNumber;

  /// No description provided for @kMeetAndGreetService.
  ///
  /// In en, this message translates to:
  /// **'Meet & Greet Service'**
  String get kMeetAndGreetService;

  /// No description provided for @kBookedHours.
  ///
  /// In en, this message translates to:
  /// **'Booked Hours'**
  String get kBookedHours;

  /// No description provided for @kTerminalNumber.
  ///
  /// In en, this message translates to:
  /// **'Terminal Number'**
  String get kTerminalNumber;

  /// No description provided for @kFlightNumber.
  ///
  /// In en, this message translates to:
  /// **'Flight Number'**
  String get kFlightNumber;

  /// No description provided for @kKidsBoosterSeat.
  ///
  /// In en, this message translates to:
  /// **'Kids Booster Seat'**
  String get kKidsBoosterSeat;

  /// No description provided for @kIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get kIncluded;

  /// No description provided for @kContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kContinue;

  /// No description provided for @kChooseLocations.
  ///
  /// In en, this message translates to:
  /// **'Choose Locations'**
  String get kChooseLocations;

  /// No description provided for @kChooseRide.
  ///
  /// In en, this message translates to:
  /// **'Choose Ride'**
  String get kChooseRide;

  /// No description provided for @kChooseYourRide.
  ///
  /// In en, this message translates to:
  /// **'Choose\nyour Ride'**
  String get kChooseYourRide;

  /// No description provided for @kRouteSummary.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} | {distance}km'**
  String kRouteSummary(String from, String to, String distance);

  /// No description provided for @kEstimatedFare.
  ///
  /// In en, this message translates to:
  /// **'(Estimated Fare)'**
  String get kEstimatedFare;

  /// No description provided for @kEstimatingFare.
  ///
  /// In en, this message translates to:
  /// **'Estimating fare…'**
  String get kEstimatingFare;

  /// No description provided for @kBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get kBookNow;

  /// No description provided for @kRideBooked.
  ///
  /// In en, this message translates to:
  /// **'Your {vehicle} Ride is booked.'**
  String kRideBooked(String vehicle);

  /// No description provided for @kShareRide.
  ///
  /// In en, this message translates to:
  /// **'Share Ride'**
  String get kShareRide;

  /// No description provided for @kPickupDate.
  ///
  /// In en, this message translates to:
  /// **'Pickup date'**
  String get kPickupDate;

  /// No description provided for @kBookACar.
  ///
  /// In en, this message translates to:
  /// **'Book a Car'**
  String get kBookACar;

  /// No description provided for @kScheduleYourRideNow.
  ///
  /// In en, this message translates to:
  /// **'Schedule your ride now'**
  String get kScheduleYourRideNow;

  /// No description provided for @kEvent.
  ///
  /// In en, this message translates to:
  /// **'Event:'**
  String get kEvent;

  /// No description provided for @kDateAtTime.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String kDateAtTime(String date, String time);

  /// No description provided for @kSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get kSchedule;

  /// No description provided for @kPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get kPreviousMonth;

  /// No description provided for @kNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get kNextMonth;

  /// No description provided for @kCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get kCurrentLocation;

  /// No description provided for @kFetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location…'**
  String get kFetchingLocation;

  /// No description provided for @kWhereAreYouGoing.
  ///
  /// In en, this message translates to:
  /// **'Where are you going?'**
  String get kWhereAreYouGoing;

  /// No description provided for @kRecentDestinations.
  ///
  /// In en, this message translates to:
  /// **'Recent Destinations'**
  String get kRecentDestinations;

  /// No description provided for @kRemoveAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Address?'**
  String get kRemoveAddressTitle;

  /// No description provided for @kRemoveAddressMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this address from your recent destinations?'**
  String get kRemoveAddressMessage;

  /// No description provided for @kAddressRemoved.
  ///
  /// In en, this message translates to:
  /// **'Address removed'**
  String get kAddressRemoved;

  /// No description provided for @kMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get kMap;

  /// No description provided for @kSelectYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Select your location'**
  String get kSelectYourLocation;

  /// No description provided for @kChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kChange;

  /// No description provided for @kNewEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get kNewEmailAddress;

  /// No description provided for @kChangeEmailHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to your new email to verify it.'**
  String get kChangeEmailHint;

  /// No description provided for @kChangePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to your new phone number to verify it.'**
  String get kChangePhoneHint;

  /// No description provided for @kSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get kSendCode;

  /// No description provided for @kNewUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New Update Available'**
  String get kNewUpdateAvailable;

  /// No description provided for @kNewUpdateAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of LUX Enroute is here! Update now for improved performance, new features, and a smoother ride experience.'**
  String get kNewUpdateAvailableMessage;

  /// No description provided for @kUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get kUpdateNow;

  /// No description provided for @kUpdateLater.
  ///
  /// In en, this message translates to:
  /// **'Update Later'**
  String get kUpdateLater;

  /// No description provided for @kEditNumber.
  ///
  /// In en, this message translates to:
  /// **'Edit number'**
  String get kEditNumber;

  /// No description provided for @kEditEmail.
  ///
  /// In en, this message translates to:
  /// **'Edit email'**
  String get kEditEmail;

  /// No description provided for @kSelectPickup.
  ///
  /// In en, this message translates to:
  /// **'Select Pickup'**
  String get kSelectPickup;

  /// No description provided for @kSelectDrop.
  ///
  /// In en, this message translates to:
  /// **'Select Drop'**
  String get kSelectDrop;

  /// No description provided for @kAddressNotFound.
  ///
  /// In en, this message translates to:
  /// **'No address here. Move the pin a little.'**
  String get kAddressNotFound;

  /// No description provided for @kMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get kMyLocation;

  /// No description provided for @kRecenterMap.
  ///
  /// In en, this message translates to:
  /// **'Re-center map'**
  String get kRecenterMap;

  /// No description provided for @kLocationPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow location access so dispatch can send you nearby rides and your rider can see you on the way.'**
  String get kLocationPermissionMessage;

  /// No description provided for @kPreciseLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on Precise Location so dispatch and your rider see exactly where you are.'**
  String get kPreciseLocationMessage;

  /// No description provided for @kNotificationPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications so you don\'t miss ride offers and ride updates.'**
  String get kNotificationPermissionMessage;

  /// No description provided for @kLocationSharingChannel.
  ///
  /// In en, this message translates to:
  /// **'Location sharing'**
  String get kLocationSharingChannel;

  /// No description provided for @kLocationSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your location'**
  String get kLocationSharingTitle;

  /// No description provided for @kLocationSharingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You get nearby ride requests while you\'re signed in.'**
  String get kLocationSharingSubtitle;

  /// System notification settings: name of the channel for ride updates.
  ///
  /// In en, this message translates to:
  /// **'Ride updates'**
  String get kNotificationChannelBookings;

  /// System notification settings: description of the ride updates channel.
  ///
  /// In en, this message translates to:
  /// **'New ride assignments and ride status updates.'**
  String get kNotificationChannelBookingsDescription;

  /// System notification settings: name of the channel for other notifications.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get kNotificationChannelGeneral;

  /// System notification settings: description of the general channel.
  ///
  /// In en, this message translates to:
  /// **'Account updates, offers and announcements.'**
  String get kNotificationChannelGeneralDescription;

  /// Hourly ride: an hours option, e.g. "3 hours".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String kHoursOption(int count);

  /// Floating ride card: booking type of an hourly ride with its booked hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hourly · 1 hour} other{Hourly · {count} hours}}'**
  String kHourlyRideHours(int count);

  /// Where to? (hourly): warning title.
  ///
  /// In en, this message translates to:
  /// **'Charged for all booked hours'**
  String get kHourlyChargeTitle;

  /// Where to? (hourly): warning message.
  ///
  /// In en, this message translates to:
  /// **'Ending the ride early doesn\'t lower the price. Need more time? Extend the hours during the ride.'**
  String get kHourlyChargeMessage;

  /// Where to?: pickup missing.
  ///
  /// In en, this message translates to:
  /// **'Please select a pickup location'**
  String get kPickupLocationRequired;

  /// Where to?: drop-off missing.
  ///
  /// In en, this message translates to:
  /// **'Please select a drop-off location'**
  String get kDropOffLocationRequired;

  /// Where to?: hourly ride without hours.
  ///
  /// In en, this message translates to:
  /// **'Please select the hours'**
  String get kHoursRequired;

  /// Where to?: pickup time missing.
  ///
  /// In en, this message translates to:
  /// **'Please select the pickup date & time'**
  String get kPickupTimeRequired;

  /// Where to?: airport pickup without terminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal details are required'**
  String get kTerminalRequired;

  /// Where to?: airport pickup without flight number.
  ///
  /// In en, this message translates to:
  /// **'Flight number is required'**
  String get kFlightNumberRequired;

  /// Where to?: flight number format.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid flight number, e.g. AA123'**
  String get kInvalidFlightNumber;

  /// Choose your Ride: no vehicle for the trip.
  ///
  /// In en, this message translates to:
  /// **'No rides available'**
  String get kNoVehiclesTitle;

  /// Choose your Ride: empty message.
  ///
  /// In en, this message translates to:
  /// **'No vehicles are available for this trip. Try another time or ride type.'**
  String get kNoVehiclesMessage;

  /// Retry button.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get kRetry;

  /// Book Now without a default card.
  ///
  /// In en, this message translates to:
  /// **'Add a payment card to book your ride.'**
  String get kAddCardToBook;

  /// Book Now: the card hold failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t hold the fare on your card. Please choose another card and try again.'**
  String get kCardHoldFailed;

  /// Cancel Ride: success toast when the server sends no message.
  ///
  /// In en, this message translates to:
  /// **'Your ride has been cancelled.'**
  String get kRideCancelledMessage;

  /// Ride Summary: app bar title.
  ///
  /// In en, this message translates to:
  /// **'Ride Summary'**
  String get kRideSummary;

  /// Ride Summary: section title.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get kCustomerDetails;

  /// Ride Summary: customer name field hint.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get kCustomerName;

  /// Ride Summary: note for the driver, field hint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for your driver (optional)'**
  String get kNotes;

  /// Welcome: tagline under the logo.
  ///
  /// In en, this message translates to:
  /// **'Your premium ride experience starts here. Sign in to manage your rides with ease.'**
  String get kDriverWelcomeTagline;

  /// Welcome: text before the Sign Up link.
  ///
  /// In en, this message translates to:
  /// **'New to LUX Enroute?'**
  String get kNewToLuxEnroute;

  /// Login: subtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to your LUX Enroute driver account to manage your rides and get back on the road.'**
  String get kDriverSignInSubtitle;

  /// No description provided for @kVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get kVehicleDetails;

  /// No description provided for @kVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Type'**
  String get kVehicleType;

  /// No description provided for @kSelectVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle Type'**
  String get kSelectVehicleType;

  /// No description provided for @kVehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Make'**
  String get kVehicleMake;

  /// Vehicle Details: hint of the make field (e.g. Mercedes).
  ///
  /// In en, this message translates to:
  /// **'Enter your vehicle make'**
  String get kVehicleMakeHint;

  /// No description provided for @kVehiclePlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Registration Plate Number'**
  String get kVehiclePlateNumber;

  /// No description provided for @kVehiclePlateNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your plate number'**
  String get kVehiclePlateNumberHint;

  /// No description provided for @kVehicleName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Name'**
  String get kVehicleName;

  /// Vehicle Details: hint of the vehicle name field (e.g. Mercedes E-Class).
  ///
  /// In en, this message translates to:
  /// **'Enter your vehicle model'**
  String get kVehicleNameHint;

  /// No description provided for @kVehicleRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Registration Number'**
  String get kVehicleRegistrationNumber;

  /// No description provided for @kVehicleRegistrationNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your registration number'**
  String get kVehicleRegistrationNumberHint;

  /// No description provided for @kSelectExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Select expiry date'**
  String get kSelectExpiryDate;

  /// Vehicle Details: title of a document's expiry date field.
  ///
  /// In en, this message translates to:
  /// **'{document} Expiry Date'**
  String kDocumentExpiryDate(String document);

  /// No description provided for @kHasAirportPermit.
  ///
  /// In en, this message translates to:
  /// **'I have an airport permit'**
  String get kHasAirportPermit;

  /// No description provided for @kChooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Image'**
  String get kChooseImage;

  /// No description provided for @kTapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload'**
  String get kTapToUpload;

  /// Vehicle Details: a required image card is empty.
  ///
  /// In en, this message translates to:
  /// **'Please add your {document}.'**
  String kDocumentRequired(String document);

  /// A required text field is empty (toast on submit).
  ///
  /// In en, this message translates to:
  /// **'Please enter your {field}.'**
  String kFieldIsRequired(String field);

  /// Vehicle Details: the make has characters or a length the country's rules don't allow.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid vehicle make (letters, numbers, spaces or hyphens).'**
  String get kVehicleMakeInvalid;

  /// Vehicle Details: the model has characters or a length the country's rules don't allow.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid vehicle model (letters, numbers, spaces or hyphens).'**
  String get kVehicleNameInvalid;

  /// Vehicle Details: the plate doesn't match the country's format.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid plate number (up to {max} letters or numbers).'**
  String kVehiclePlateNumberInvalid(int max);

  /// Vehicle Details: the registration number doesn't match the country's format.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid registration number ({min}–{max} letters or numbers).'**
  String kVehicleRegistrationNumberInvalid(int min, int max);

  /// No description provided for @kProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get kProfilePhoto;

  /// No description provided for @kDrivingLicense.
  ///
  /// In en, this message translates to:
  /// **'Driving License'**
  String get kDrivingLicense;

  /// No description provided for @kVehicleRegistration.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Registration'**
  String get kVehicleRegistration;

  /// No description provided for @kVehicleInsurance.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Insurance'**
  String get kVehicleInsurance;

  /// No description provided for @kTcpCertificate.
  ///
  /// In en, this message translates to:
  /// **'TCP Certificate'**
  String get kTcpCertificate;

  /// No description provided for @kIdCardInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance ID Card'**
  String get kIdCardInsurance;

  /// No description provided for @kVehicleInspection.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Inspection'**
  String get kVehicleInspection;

  /// No description provided for @kVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Photo'**
  String get kVehiclePhoto;

  /// No description provided for @kAirportPermit.
  ///
  /// In en, this message translates to:
  /// **'Airport Permit'**
  String get kAirportPermit;

  /// No description provided for @kVehicleTypeSedan.
  ///
  /// In en, this message translates to:
  /// **'Sedan'**
  String get kVehicleTypeSedan;

  /// No description provided for @kVehicleTypeSuv.
  ///
  /// In en, this message translates to:
  /// **'SUV'**
  String get kVehicleTypeSuv;

  /// No description provided for @kVehicleTypeBusinessSuv.
  ///
  /// In en, this message translates to:
  /// **'Business SUV'**
  String get kVehicleTypeBusinessSuv;

  /// No description provided for @kVehicleTypeFirstClass.
  ///
  /// In en, this message translates to:
  /// **'First Class'**
  String get kVehicleTypeFirstClass;

  /// No description provided for @kSignUpCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account created\nsuccessfully'**
  String get kSignUpCompletedTitle;

  /// Sign-up completed: the account waits for admin approval; the driver logs in once it is activated.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing your details.\nYou can log in once your account is approved.'**
  String get kSignUpCompletedMessage;

  /// No description provided for @kBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get kBackToLogin;

  /// No description provided for @kCancelledByRider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get kCancelledByRider;

  /// No description provided for @kCancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get kCancelledByYou;

  /// No description provided for @kCancelledBySupport.
  ///
  /// In en, this message translates to:
  /// **'Lux Enroute support'**
  String get kCancelledBySupport;

  /// No description provided for @kCancelledBySystem.
  ///
  /// In en, this message translates to:
  /// **'Automatically (no driver available)'**
  String get kCancelledBySystem;

  /// Upcoming Rides: toast after the driver gives a ride up, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Ride cancelled'**
  String get kRideCancelled;

  /// Toast when a ride the driver has open is cancelled by the customer, admin or system (push).
  ///
  /// In en, this message translates to:
  /// **'This ride was cancelled.'**
  String get kRideCancelledNotice;

  /// Toast when the admin moves a ride the driver has open to another driver (push).
  ///
  /// In en, this message translates to:
  /// **'This ride was given to another driver.'**
  String get kRideReassignedNotice;

  /// Toast when a ride the driver has open can no longer be seen (an offer another driver took).
  ///
  /// In en, this message translates to:
  /// **'This ride is no longer available.'**
  String get kRideUnavailableNotice;

  /// Ride Details: Booking ID.
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get kBookingId;

  /// Ride Details: Notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get kNotesTitle;

  /// Ride Details: Fare Breakdown.
  ///
  /// In en, this message translates to:
  /// **'Fare Breakdown'**
  String get kFareBreakdown;

  /// Ride Details: Subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get kSubtotal;

  /// Ride Details: Total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kTotal;

  /// Ride Details: Cancelled by.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by'**
  String get kCancelledBy;

  /// Ride Details: Cancelled on.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on'**
  String get kCancelledOn;

  /// Ride Details: when the driver rejected the ride.
  ///
  /// In en, this message translates to:
  /// **'Rejected on'**
  String get kRejectedOn;

  /// Ride Details: Reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get kCancellationReason;

  /// Ride Request: title for a pickup / drop-off ride.
  ///
  /// In en, this message translates to:
  /// **'Pick & Drop Ride'**
  String get kRideRequestPointToPoint;

  /// Ride Request: title for an hourly ride.
  ///
  /// In en, this message translates to:
  /// **'Hourly Ride'**
  String get kRideRequestHourly;

  /// Ride Request: heading above the rider's note.
  ///
  /// In en, this message translates to:
  /// **'Note:'**
  String get kNoteLabel;

  /// Ride Request: accept the ride.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get kAccept;

  /// Upcoming Rides: reject a ride request (open dispatch offer).
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get kReject;

  /// Upcoming Rides: badge on a ride request the driver hasn't answered yet.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get kNewRideRequest;

  /// Ride offer dialog (shown over any screen): title.
  ///
  /// In en, this message translates to:
  /// **'New Ride Request'**
  String get kNewRideRequestTitle;

  /// Ride offer dialog and request card: time left to accept or reject (00:20).
  ///
  /// In en, this message translates to:
  /// **'Respond in {time}'**
  String kRespondIn(String time);

  /// Reject ride request dialog: title.
  ///
  /// In en, this message translates to:
  /// **'Reject Ride'**
  String get kRejectRide;

  /// Reject ride request dialog: message.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this ride request?'**
  String get kRejectRideMessage;

  /// Reject ride request dialog: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Yes, Reject'**
  String get kYesReject;

  /// Toast after the driver accepts a ride request, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Ride accepted'**
  String get kRideAccepted;

  /// Toast after the driver rejects a ride request, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Ride request rejected'**
  String get kRideRejected;

  /// Active Ride: button that tells the rider the driver is on the way.
  ///
  /// In en, this message translates to:
  /// **'Enroute'**
  String get kEnroute;

  /// Active Ride: button pressed on reaching the pickup.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get kArrived;

  /// Active Ride: button that starts the trip once the rider is on board.
  ///
  /// In en, this message translates to:
  /// **'Start Trip'**
  String get kStartTrip;

  /// Active Ride: button (and confirm dialog title) that ends the trip.
  ///
  /// In en, this message translates to:
  /// **'Complete Trip'**
  String get kCompleteTrip;

  /// Active Ride: Complete Trip confirmation message.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to complete this trip? The rider will be charged the final fare.'**
  String get kCompleteTripMessage;

  /// Active Ride: confirms completing the trip.
  ///
  /// In en, this message translates to:
  /// **'Yes, Complete'**
  String get kYesComplete;

  /// Active Ride: toast after Enroute, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'You\'re on your way'**
  String get kRideEnRouteDone;

  /// Active Ride: toast after Arrived, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Marked as arrived'**
  String get kRideArrivedDone;

  /// Active Ride: toast after Start Trip, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get kRideStartedDone;

  /// Active Ride: toast after Complete Trip, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Trip completed'**
  String get kRideCompletedDone;

  /// Active Ride: fallback toast after a ride status change.
  ///
  /// In en, this message translates to:
  /// **'Ride updated'**
  String get kRideUpdated;

  /// Active Ride: call button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Call rider'**
  String get kCallRider;

  /// Active Ride: toast when the phone app could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call'**
  String get kCouldNotCall;

  /// Active Ride: label of the date the ride was booked.
  ///
  /// In en, this message translates to:
  /// **'Booked On'**
  String get kBookedOn;

  /// Active Ride: label of the scheduled pickup time.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get kPickupTime;

  /// Ride Details: opens Active Ride for an accepted ride.
  ///
  /// In en, this message translates to:
  /// **'Go to Ride'**
  String get kGoToRide;

  /// Rate Rider: card title.
  ///
  /// In en, this message translates to:
  /// **'Your ride is complete!'**
  String get kRideComplete;

  /// Rate Rider: when the ride was booked.
  ///
  /// In en, this message translates to:
  /// **'Booked on: {date}'**
  String kBookedOnDate(String date);

  /// Rate Rider: app bar title.
  ///
  /// In en, this message translates to:
  /// **'Rate your rider'**
  String get kRateRider;

  /// Rate Rider: card message.
  ///
  /// In en, this message translates to:
  /// **'Rate the rider based on your experience on this ride.'**
  String get kRateRiderMessage;

  /// Rating bar: star tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String kRateStars(int count);

  /// Rate Rider: remarks field title.
  ///
  /// In en, this message translates to:
  /// **'Give Feedback and Suggestion'**
  String get kFeedbackTitle;

  /// Hint of the feedback field on the rate rider screen
  ///
  /// In en, this message translates to:
  /// **'Share your feedback or suggestions (optional)'**
  String get kFeedbackHint;

  /// Rate Rider: skips rating the rider.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get kSkip;

  /// Rate Rider: sends the rating.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get kSubmit;

  /// Rate Rider: toast after the rating is sent, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback'**
  String get kRatingSubmitted;

  /// Active Ride: chat button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Chat with rider'**
  String get kChatWithRider;

  /// Chat: empty state title when there are no messages.
  ///
  /// In en, this message translates to:
  /// **'No Conversations Yet!'**
  String get kNoConversationsYet;

  /// Chat: composer hint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get kTypeMessage;

  /// Chat: send button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get kSendMessage;

  /// Chat: day divider for today (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get kToday;

  /// Chat: day divider for yesterday (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get kYesterday;

  /// Chat: time under a message sent less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get kNow;

  /// Chat: under our message until the broker confirms it.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get kSending;

  /// Chat: under our message when it could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get kMessageNotSent;

  /// Chat: app bar subtitle while the other person has the chat open.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get kOnline;

  /// Chat: screen-reader label of a photo message, and the inbox preview of one.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get kChatPhoto;

  /// Chat: attach button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get kSendPhoto;

  /// Settings row and Conversations screen title.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get kMessages;

  /// Conversations: search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get kSearchByName;

  /// Conversations: delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get kDeleteConversationTitle;

  /// Conversations: delete confirmation message.
  ///
  /// In en, this message translates to:
  /// **'This chat will be removed from your list.'**
  String get kDeleteConversationMessage;

  /// Conversations: confirm delete button.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete'**
  String get kYesDelete;

  /// Conversations: toast after a delete when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Chat deleted'**
  String get kConversationDeleted;

  /// Screen-reader label of an unread badge.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String kUnreadCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
