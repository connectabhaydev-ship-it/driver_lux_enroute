// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get kSomethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get kYouAreOffline => 'You are offline';

  @override
  String get kYouAreOnline => 'You are back online';

  @override
  String get kSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get kCancel => 'Cancel';

  @override
  String get kPleaseWait => 'Please wait';

  @override
  String get kOpenSettings => 'Open Settings';

  @override
  String get kPermissionRequired => 'Permission Required';

  @override
  String get kUploadPhoto => 'Upload Photo';

  @override
  String get kTakePhoto => 'Take Photo';

  @override
  String get kChooseFromGallery => 'Choose from Gallery';

  @override
  String get kCropImage => 'Crop Image';

  @override
  String get kCameraPermissionDescription =>
      'Camera access is off. Allow it in Settings to take a photo.';

  @override
  String get kPhotosPermissionDescription =>
      'Photo access is off. Allow it in Settings to choose a photo.';

  @override
  String get kPermissionRequiredDescription =>
      'This permission is required to use this feature. Please enable it in settings.';

  @override
  String get kErrorTimeout =>
      'The connection timed out. Please check your internet connection.';

  @override
  String get kErrorNoInternet => 'No internet connection.';

  @override
  String get kErrorBadCertificate => 'The connection is not secure.';

  @override
  String get kErrorDataFormat => 'Received data in an unexpected format.';

  @override
  String kErrorServer(int statusCode) {
    return 'The server is not responding ($statusCode). Please try again in a moment.';
  }

  @override
  String kErrorBadResponse(int statusCode) {
    return 'Received an invalid response from the server ($statusCode).';
  }

  @override
  String get kFieldRequired => 'This field is required';

  @override
  String get kEmailRequired => 'Email is required';

  @override
  String get kInvalidEmail => 'Please enter a valid email address';

  @override
  String get kPasswordRequired => 'Password is required';

  @override
  String get kInvalidPassword =>
      'Password must be at least 8 characters, include an uppercase letter, a number, and a special character';

  @override
  String get kConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get kPasswordDoNotMatch => 'Passwords do not match';

  @override
  String get kNewPasswordRequired => 'New password is required';

  @override
  String get kInvalidNewPassword =>
      'New password must be at least 8 characters, include an uppercase letter, a number, and a special character';

  @override
  String get kOldNewCannotBeSame =>
      'New password cannot be the same as the old password';

  @override
  String get kNameRequired => 'Name is required';

  @override
  String get kInvalidName => 'Please enter a valid name';

  @override
  String get kFirstNameRequired => 'First name is required';

  @override
  String get kInvalidFirstName => 'Please enter a valid first name';

  @override
  String get kLastNameRequired => 'Last name is required';

  @override
  String get kInvalidLastName => 'Please enter a valid last name';

  @override
  String get kUsernameEmpty => 'Username cannot be empty';

  @override
  String get kUsernameLengthError =>
      'Username must be between 3 and 16 characters';

  @override
  String get kUsernameInvalidChars =>
      'Username can contain only letters, numbers, _ and -';

  @override
  String get kMobileNumberRequired => 'Phone number is required';

  @override
  String get kInvalidMobileNumber =>
      'Phone number must contain only digits and be 7 to 15 digits long';

  @override
  String kInvalidMobileForCountry(String country) {
    return 'Enter a valid $country phone number';
  }

  @override
  String get kSelectCountry => 'Select country';

  @override
  String get kSearchCountry => 'Search country or code';

  @override
  String get kOtpRequired => 'OTP is required';

  @override
  String kOtpWrongLength(int length) {
    return 'OTP must be $length digits long';
  }

  @override
  String get kOtpDigitsOnly => 'OTP must contain digits only';

  @override
  String get kEmailAddress => 'Email address';

  @override
  String get kEnterYourEmail => 'Enter your email address';

  @override
  String get kPassword => 'Password';

  @override
  String get kEnterYourPassword => 'Enter your password';

  @override
  String get kShowPassword => 'Show password';

  @override
  String get kHidePassword => 'Hide password';

  @override
  String get kConfirmPassword => 'Confirm password';

  @override
  String get kEnterConfirmPassword => 'Re-enter your password';

  @override
  String get kVerificationCode => 'Verification code';

  @override
  String get kPhoneNumber => 'Phone number';

  @override
  String get kEnterYourPhone => 'Enter your phone number';

  @override
  String get kResendCodeIn => 'Resend code in';

  @override
  String get kResendCode => 'Resend code';

  @override
  String get kEditPhoto => 'Edit photo';

  @override
  String get kWelcomeTitleStart => 'Your ride,';

  @override
  String get kWelcomeTitleAccent => 'planned ahead';

  @override
  String get kWelcomeSubtitle =>
      'Schedule your pickup at least 2 hours in advance.';

  @override
  String get kContinueWithEmail => 'Continue with email';

  @override
  String get kContinueWithApple => 'Continue with Apple';

  @override
  String get kContinueWithGoogle => 'Continue with Google';

  @override
  String get kOr => 'OR';

  @override
  String get kOrContinueWith => 'or continue with';

  @override
  String get kApple => 'Apple';

  @override
  String get kGoogle => 'Google';

  @override
  String get kNoAccount => 'Don\'t have an account?';

  @override
  String get kSignUp => 'Sign Up';

  @override
  String get kHaveAccount => 'Already have an account?';

  @override
  String get kLogIn => 'Log in';

  @override
  String get kComingSoon => 'Coming soon';

  @override
  String get kCouldNotOpenLink => 'Couldn\'t open the link';

  @override
  String get kWelcomeBack => 'Welcome back';

  @override
  String get kSignInSubtitle => 'Sign in to start your next ride.';

  @override
  String get kForgotPassword => 'Forgot password?';

  @override
  String get kLogin => 'Login';

  @override
  String get kTermsOfService => 'Terms of Service';

  @override
  String get kPrivacyPolicy => 'Privacy Policy';

  @override
  String get kCreateYourAccount => 'Create your account';

  @override
  String get kCreateAccountSubtitle =>
      'A few details, then you\'re ready to drive.';

  @override
  String get kFullName => 'Full name';

  @override
  String get kEnterFullName => 'Enter your full name';

  @override
  String get kAgreeToTerms =>
      'I agree to the Terms of Service and Privacy Policy.';

  @override
  String get kAcceptTermsRequired =>
      'Please accept the Terms of Service and Privacy Policy.';

  @override
  String get kCreateAccount => 'Create Account';

  @override
  String get kVerifyYourEmail => 'Verify your email';

  @override
  String get kVerifyYourPhone => 'Verify your phone';

  @override
  String kEnterCodeSentTo(int length, String destination) {
    return 'Enter the $length-digit code sent to $destination';
  }

  @override
  String get kVerify => 'Verify';

  @override
  String get kChangeEmail => 'Change email';

  @override
  String get kChangePhoneNumber => 'Change phone number';

  @override
  String get kForgotPasswordSubtitle =>
      'Enter your account phone number and we\'ll send you a verification code.';

  @override
  String get kSendVerificationCode => 'Send Verification Code';

  @override
  String get kSetNewPassword => 'Set a new password';

  @override
  String get kSetNewPasswordSubtitle =>
      'Choose a password you haven\'t used before.';

  @override
  String get kResetPassword => 'Reset Password';

  @override
  String get kResetPasswordFootnote =>
      'After resetting, sign in with your new password.';

  @override
  String get kPasswordResetDone =>
      'Your password has been reset. Please sign in.';

  @override
  String get kPasswordChanged => 'Your password has been changed.';

  @override
  String get kHome => 'Home';

  @override
  String get kTripHistory => 'Ride History';

  @override
  String get kEarnings => 'Earnings';

  @override
  String get kTotalEarnings => 'Total Earnings';

  @override
  String get kLatestTransactions => 'Latest Transactions';

  @override
  String get kAll => 'All';

  @override
  String get kPending => 'Pending';

  @override
  String get kPaid => 'Paid';

  @override
  String get kFilter => 'Filter';

  @override
  String get kClearFilters => 'Clear filters';

  @override
  String get kApplyFilters => 'Apply filters';

  @override
  String get kStatus => 'Status';

  @override
  String get kWeek => 'Week';

  @override
  String kFilterValue(String value) {
    return 'Filter: $value';
  }

  @override
  String get kNoWeeks => 'No weeks yet';

  @override
  String get kNoTransactions => 'No transactions yet';

  @override
  String get kNoTransactionsMessage =>
      'Your completed rides and what you earned on them will appear here.';

  @override
  String get kSettings => 'Settings';

  @override
  String get kHistory => 'History';

  @override
  String get kUpcoming => 'Upcoming';

  @override
  String get kNoUpcomingRides => 'No upcoming rides';

  @override
  String get kNoUpcomingRidesMessage =>
      'Rides assigned to you will appear here.';

  @override
  String get kNoCompletedRides => 'No completed rides';

  @override
  String get kNoCompletedRidesMessage =>
      'Your completed rides will appear here.';

  @override
  String get kNoCancelledRides => 'No cancelled rides';

  @override
  String get kNoCancelledRidesMessage =>
      'Rides that were cancelled will appear here.';

  @override
  String get kPickupCaption => 'PICKUP';

  @override
  String get kDropOffCaption => 'DROP-OFF';

  @override
  String get kViewTripDetails => 'View ride details';

  @override
  String get kTripAccepted => 'Accepted';

  @override
  String get kTripEnRoute => 'On the way to pickup';

  @override
  String get kTripArrived => 'At pickup';

  @override
  String get kTripRejected => 'Rejected';

  @override
  String get kTripOnTrip => 'On trip';

  @override
  String get kTripCompleted => 'Completed';

  @override
  String get kTripCancelled => 'Cancelled';

  @override
  String get kTripDetails => 'Ride Details';

  @override
  String get kCancelRide => 'Cancel Ride';

  @override
  String get kCancelRideMessage => 'Are you sure you want to cancel this ride?';

  @override
  String get kYesCancel => 'Yes, Cancel';

  @override
  String get kCancelRideTitle => 'Cancel this scheduled ride?';

  @override
  String get kCancelRideSubtitle =>
      'Review any cancellation fee before confirming.';

  @override
  String get kKeepMyRide => 'Keep my ride';

  @override
  String get kConfirmCancellation => 'Confirm Cancellation';

  @override
  String get kCancelledRide => 'Cancelled Ride';

  @override
  String get kRideWasCancelled => 'This ride was cancelled';

  @override
  String get kNoCancellationCharge => 'No cancellation charge';

  @override
  String get kBackToHome => 'Back to Home';

  @override
  String get kCopyright => 'Copyright';

  @override
  String get kHelp => 'Help';

  @override
  String get kRefundPolicy => 'Refund Policy';

  @override
  String get kPageLoadFailed => 'Couldn\'t load this page';

  @override
  String get kPageNotFound => 'Page not found';

  @override
  String get kPageNotFoundMessage =>
      'This page doesn\'t exist or is no longer available.';

  @override
  String get kGoBack => 'Go Back';

  @override
  String get kBackToPastRides => 'Back to past rides';

  @override
  String get kViewReceipt => 'View Receipt';

  @override
  String get kAmountPaid => 'Amount paid';

  @override
  String get kTripCaption => 'TRIP';

  @override
  String get kRideFare => 'Ride fare';

  @override
  String get kTotalPaid => 'Total paid';

  @override
  String get kReceiptHelp =>
      'Need help with this charge? Contact support from your ride details.';

  @override
  String get kBookRouteAgain => 'Book this route again';

  @override
  String get kDriverAssignmentPending => 'Driver assignment pending';

  @override
  String get kDriverAssignmentPendingMessage =>
      'Your request is received. We will notify you when a driver is assigned.';

  @override
  String get kGetHelpWithRide => 'Get help with this ride';

  @override
  String get kRideSupport => 'Ride Support';

  @override
  String get kHowCanWeHelp => 'How can we help?';

  @override
  String get kSupportPickupOrDriver => 'Pickup or driver issue';

  @override
  String get kSupportPickupOrDriverHint => 'Get help with your scheduled ride.';

  @override
  String get kSupportFarePayment => 'Fare, payment or cancellation';

  @override
  String get kSupportFarePaymentHint =>
      'Include the booking reference with your support request.';

  @override
  String get kBackToTripDetails => 'Back to ride details';

  @override
  String get kMoreOptions => 'More options';

  @override
  String kTripDurationDistance(int minutes, String distance) {
    return '$minutes min - $distance Km';
  }

  @override
  String get kYourEarning => 'Your earning';

  @override
  String kTripDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get kProfile => 'Profile';

  @override
  String get kLogout => 'Logout';

  @override
  String get kPersonalDetails => 'Personal Details';

  @override
  String get kEdit => 'Edit';

  @override
  String get kEditProfile => 'Edit Profile';

  @override
  String get kSaveChanges => 'Save Changes';

  @override
  String get kProfileUpdated => 'Your profile has been updated.';

  @override
  String get kProfilePhotoUpdated => 'Your profile photo has been updated.';

  @override
  String get kVehicleDetailsUpdated =>
      'Your vehicle details have been updated.';

  @override
  String get kAddAccount => 'Add Account';

  @override
  String get kCardNumber => 'Card Number';

  @override
  String get kCardNumberHint => 'xxxx-xxxx-xxxx-xxxx';

  @override
  String get kCardHolderName => 'Card Holder Name';

  @override
  String get kEnterCardHolderName => 'Enter Card Holder Name';

  @override
  String get kExpiryDate => 'Expiry Date';

  @override
  String get kExpiryDateHint => 'MM-YYYY';

  @override
  String get kCvv => 'CVV';

  @override
  String get kCvvHint => 'xxx';

  @override
  String get kCardNumberRequired => 'Card number is required';

  @override
  String get kInvalidCardNumber => 'Please enter a valid card number';

  @override
  String get kCardHolderNameRequired => 'Card holder name is required';

  @override
  String get kInvalidCardHolderName => 'Please enter a valid card holder name';

  @override
  String get kExpiryDateRequired => 'Expiry date is required';

  @override
  String get kInvalidExpiryDate => 'Please enter the expiry date as MM-YYYY';

  @override
  String get kCardExpired => 'This card has expired';

  @override
  String get kCvvRequired => 'CVV is required';

  @override
  String get kInvalidCvv => 'Please enter a valid CVV';

  @override
  String get kChangePassword => 'Change Password';

  @override
  String get kCurrentPassword => 'Current Password';

  @override
  String get kNewPassword => 'New Password';

  @override
  String get kConfirmNewPassword => 'Confirm New Password';

  @override
  String get kPayment => 'Payment';

  @override
  String get kAddCard => 'Add card';

  @override
  String get kNoSavedCards => 'No Saved Cards';

  @override
  String get kNoSavedCardsMessage => 'Add a card to pay for your rides faster';

  @override
  String get kAddYourCard => 'Add your card';

  @override
  String get kCardSchemeVisa => 'Visa';

  @override
  String get kCardSchemeMastercard => 'Mastercard';

  @override
  String get kCardSchemeAmex => 'American Express';

  @override
  String get kCardSchemeDiscover => 'Discover';

  @override
  String get kCardSchemeOther => 'Card';

  @override
  String get kCardAdded => 'Card added';

  @override
  String get kCardRemoved => 'Card removed';

  @override
  String get kRemove => 'Remove';

  @override
  String get kRemoveCard => 'Remove card';

  @override
  String get kRemoveCardTitle => 'Remove Card?';

  @override
  String get kRemoveCardMessage => 'Are you sure you want to remove this card?';

  @override
  String get kDefaultCard => 'Default';

  @override
  String get kSetAsDefault => 'Set as default';

  @override
  String get kDefaultCardSet => 'Default card updated';

  @override
  String get kCardFundingCredit => 'Credit';

  @override
  String get kCardFundingDebit => 'Debit';

  @override
  String kCardExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String kCardExpiredOn(String date) {
    return 'Expired $date';
  }

  @override
  String get kDeleteAccount => 'Delete Account';

  @override
  String get kDeleteAccountTitle => 'Delete Account?';

  @override
  String get kDeleteAccountMessage =>
      'Are you sure you want to delete your account?';

  @override
  String get kAccountDeleted => 'Your account has been deleted.';

  @override
  String get kLogoutTitle => 'Leaving Already?';

  @override
  String get kLogoutMessage =>
      'Are you sure you want to log out of your account?';

  @override
  String get kDriverDetails => 'Driver Details';

  @override
  String get kDisclaimer => 'Disclaimer';

  @override
  String get kTermsAndConditions => 'Terms and Conditions';

  @override
  String get kGoodMorning => 'Good Morning';

  @override
  String get kGoodAfternoon => 'Good Afternoon';

  @override
  String get kGoodEvening => 'Good Evening';

  @override
  String kGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get kNotifications => 'Notifications';

  @override
  String get kWhereTo => 'Where to?';

  @override
  String get kEnterDropOffLocation => 'Enter DropOff Location';

  @override
  String get kDropOffHintAirport => 'Heading to the airport?';

  @override
  String get kDropOffHintHotel => 'Back to your hotel?';

  @override
  String get kDropOffHintMeeting => 'Off to a business meeting?';

  @override
  String get kDropOffHintDinner => 'Dinner reservation tonight?';

  @override
  String get kPickupDropOff => 'Pickup / Drop Off';

  @override
  String get kOptionForHourly => 'Option for Hourly';

  @override
  String get kEnterPickupLocation => 'Enter Pickup Location';

  @override
  String get kSelectHours => 'Select Hours';

  @override
  String get kSelectDateTime => 'Select Date & Time';

  @override
  String get kIncludingKidsBoosterSeat => 'Including Kids booster seat';

  @override
  String get kIsAirportPickupLocation => 'Is it Airport Pickup Location';

  @override
  String get kEnterTerminalNumber => 'Enter Terminal Number';

  @override
  String get kEnterFlightNumber => 'Enter Flight Number';

  @override
  String get kMeetAndGreetService => 'Meet & Greet Service';

  @override
  String get kBookedHours => 'Booked Hours';

  @override
  String get kTerminalNumber => 'Terminal Number';

  @override
  String get kFlightNumber => 'Flight Number';

  @override
  String get kKidsBoosterSeat => 'Kids Booster Seat';

  @override
  String get kIncluded => 'Included';

  @override
  String get kContinue => 'Continue';

  @override
  String get kChooseLocations => 'Choose Locations';

  @override
  String get kChooseRide => 'Choose Ride';

  @override
  String get kChooseYourRide => 'Choose\nyour Ride';

  @override
  String kRouteSummary(String from, String to, String distance) {
    return '$from → $to | ${distance}km';
  }

  @override
  String get kEstimatedFare => '(Estimated Fare)';

  @override
  String get kEstimatingFare => 'Estimating fare…';

  @override
  String get kBookNow => 'Book Now';

  @override
  String kRideBooked(String vehicle) {
    return 'Your $vehicle Ride is booked.';
  }

  @override
  String get kShareRide => 'Share Ride';

  @override
  String get kPickupDate => 'Pickup date';

  @override
  String get kBookACar => 'Book a Car';

  @override
  String get kScheduleYourRideNow => 'Schedule your ride now';

  @override
  String get kEvent => 'Event:';

  @override
  String kDateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get kSchedule => 'Schedule';

  @override
  String get kPreviousMonth => 'Previous month';

  @override
  String get kNextMonth => 'Next month';

  @override
  String get kCurrentLocation => 'Current Location';

  @override
  String get kFetchingLocation => 'Fetching location…';

  @override
  String get kWhereAreYouGoing => 'Where are you going?';

  @override
  String get kRecentDestinations => 'Recent Destinations';

  @override
  String get kRemoveAddressTitle => 'Remove Address?';

  @override
  String get kRemoveAddressMessage =>
      'Are you sure you want to remove this address from your recent destinations?';

  @override
  String get kAddressRemoved => 'Address removed';

  @override
  String get kMap => 'Map';

  @override
  String get kSelectYourLocation => 'Select your location';

  @override
  String get kChange => 'Change';

  @override
  String get kNewEmailAddress => 'New email address';

  @override
  String get kChangeEmailHint =>
      'We\'ll send a code to your new email to verify it.';

  @override
  String get kChangePhoneHint =>
      'We\'ll send a code to your new phone number to verify it.';

  @override
  String get kSendCode => 'Send Code';

  @override
  String get kNewUpdateAvailable => 'New Update Available';

  @override
  String get kNewUpdateAvailableMessage =>
      'A new version of LUX Enroute is here! Update now for improved performance, new features, and a smoother ride experience.';

  @override
  String get kUpdateNow => 'Update Now';

  @override
  String get kUpdateLater => 'Update Later';

  @override
  String get kEditNumber => 'Edit number';

  @override
  String get kEditEmail => 'Edit email';

  @override
  String get kSelectPickup => 'Select Pickup';

  @override
  String get kSelectDrop => 'Select Drop';

  @override
  String get kAddressNotFound => 'No address here. Move the pin a little.';

  @override
  String get kMyLocation => 'My location';

  @override
  String get kRecenterMap => 'Re-center map';

  @override
  String get kLocationPermissionMessage =>
      'Allow location access so dispatch can send you nearby rides and your rider can see you on the way.';

  @override
  String get kPreciseLocationMessage =>
      'Turn on Precise Location so dispatch and your rider see exactly where you are.';

  @override
  String get kNotificationPermissionMessage =>
      'Turn on notifications so you don\'t miss ride offers and ride updates.';

  @override
  String get kLocationSharingChannel => 'Location sharing';

  @override
  String get kLocationSharingTitle => 'Sharing your location';

  @override
  String get kLocationSharingSubtitle =>
      'You get nearby ride requests while you\'re signed in.';

  @override
  String get kNotificationChannelBookings => 'Ride updates';

  @override
  String get kNotificationChannelBookingsDescription =>
      'New ride assignments and ride status updates.';

  @override
  String get kNotificationChannelGeneral => 'General';

  @override
  String get kNotificationChannelGeneralDescription =>
      'Account updates, offers and announcements.';

  @override
  String kHoursOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String kHourlyRideHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hourly · $count hours',
      one: 'Hourly · 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get kHourlyChargeTitle => 'Charged for all booked hours';

  @override
  String get kHourlyChargeMessage =>
      'Ending the ride early doesn\'t lower the price. Need more time? Extend the hours during the ride.';

  @override
  String get kPickupLocationRequired => 'Please select a pickup location';

  @override
  String get kDropOffLocationRequired => 'Please select a drop-off location';

  @override
  String get kHoursRequired => 'Please select the hours';

  @override
  String get kPickupTimeRequired => 'Please select the pickup date & time';

  @override
  String get kTerminalRequired => 'Terminal details are required';

  @override
  String get kFlightNumberRequired => 'Flight number is required';

  @override
  String get kInvalidFlightNumber => 'Enter a valid flight number, e.g. AA123';

  @override
  String get kNoVehiclesTitle => 'No rides available';

  @override
  String get kNoVehiclesMessage =>
      'No vehicles are available for this trip. Try another time or ride type.';

  @override
  String get kRetry => 'Retry';

  @override
  String get kAddCardToBook => 'Add a payment card to book your ride.';

  @override
  String get kCardHoldFailed =>
      'We couldn\'t hold the fare on your card. Please choose another card and try again.';

  @override
  String get kRideCancelledMessage => 'Your ride has been cancelled.';

  @override
  String get kRideSummary => 'Ride Summary';

  @override
  String get kCustomerDetails => 'Customer Details';

  @override
  String get kCustomerName => 'Customer name';

  @override
  String get kNotes => 'Add a note for your driver (optional)';

  @override
  String get kDriverWelcomeTagline =>
      'Your premium ride experience starts here. Sign in to manage your rides with ease.';

  @override
  String get kNewToLuxEnroute => 'New to LUX Enroute?';

  @override
  String get kDriverSignInSubtitle =>
      'Log in to your LUX Enroute driver account to manage your rides and get back on the road.';

  @override
  String get kVehicleDetails => 'Vehicle Details';

  @override
  String get kVehicleType => 'Vehicle Type';

  @override
  String get kSelectVehicleType => 'Select Vehicle Type';

  @override
  String get kVehicleMake => 'Vehicle Make';

  @override
  String get kVehicleMakeHint => 'Enter your vehicle make';

  @override
  String get kVehiclePlateNumber => 'Vehicle Registration Plate Number';

  @override
  String get kVehiclePlateNumberHint => 'Enter your plate number';

  @override
  String get kVehicleName => 'Vehicle Name';

  @override
  String get kVehicleNameHint => 'Enter your vehicle model';

  @override
  String get kVehicleRegistrationNumber => 'Vehicle Registration Number';

  @override
  String get kVehicleRegistrationNumberHint => 'Enter your registration number';

  @override
  String get kSelectExpiryDate => 'Select expiry date';

  @override
  String kDocumentExpiryDate(String document) {
    return '$document Expiry Date';
  }

  @override
  String get kHasAirportPermit => 'I have an airport permit';

  @override
  String get kChooseImage => 'Choose Image';

  @override
  String get kTapToUpload => 'Tap to upload';

  @override
  String kDocumentRequired(String document) {
    return 'Please add your $document.';
  }

  @override
  String kFieldIsRequired(String field) {
    return 'Please enter your $field.';
  }

  @override
  String get kVehicleMakeInvalid =>
      'Enter a valid vehicle make (letters, numbers, spaces or hyphens).';

  @override
  String get kVehicleNameInvalid =>
      'Enter a valid vehicle model (letters, numbers, spaces or hyphens).';

  @override
  String kVehiclePlateNumberInvalid(int max) {
    return 'Enter a valid plate number (up to $max letters or numbers).';
  }

  @override
  String kVehicleRegistrationNumberInvalid(int min, int max) {
    return 'Enter a valid registration number ($min–$max letters or numbers).';
  }

  @override
  String get kProfilePhoto => 'Profile Photo';

  @override
  String get kDrivingLicense => 'Driving License';

  @override
  String get kVehicleRegistration => 'Vehicle Registration';

  @override
  String get kVehicleInsurance => 'Vehicle Insurance';

  @override
  String get kTcpCertificate => 'TCP Certificate';

  @override
  String get kIdCardInsurance => 'Insurance ID Card';

  @override
  String get kVehicleInspection => 'Vehicle Inspection';

  @override
  String get kVehiclePhoto => 'Vehicle Photo';

  @override
  String get kAirportPermit => 'Airport Permit';

  @override
  String get kVehicleTypeSedan => 'Sedan';

  @override
  String get kVehicleTypeSuv => 'SUV';

  @override
  String get kVehicleTypeBusinessSuv => 'Business SUV';

  @override
  String get kVehicleTypeFirstClass => 'First Class';

  @override
  String get kSignUpCompletedTitle => 'Account created\nsuccessfully';

  @override
  String get kSignUpCompletedMessage =>
      'Our team is reviewing your details.\nYou can log in once your account is approved.';

  @override
  String get kBackToLogin => 'Back to login';

  @override
  String get kCancelledByRider => 'Rider';

  @override
  String get kCancelledByYou => 'You';

  @override
  String get kCancelledBySupport => 'Lux Enroute support';

  @override
  String get kCancelledBySystem => 'Automatically (no driver available)';

  @override
  String get kRideCancelled => 'Ride cancelled';

  @override
  String get kRideCancelledNotice => 'This ride was cancelled.';

  @override
  String get kRideReassignedNotice => 'This ride was given to another driver.';

  @override
  String get kRideUnavailableNotice => 'This ride is no longer available.';

  @override
  String get kBookingId => 'Booking ID';

  @override
  String get kNotesTitle => 'Notes';

  @override
  String get kFareBreakdown => 'Fare Breakdown';

  @override
  String get kSubtotal => 'Subtotal';

  @override
  String get kTotal => 'Total';

  @override
  String get kCancelledBy => 'Cancelled by';

  @override
  String get kCancelledOn => 'Cancelled on';

  @override
  String get kRejectedOn => 'Rejected on';

  @override
  String get kCancellationReason => 'Reason';

  @override
  String get kRideRequestPointToPoint => 'Pick & Drop Ride';

  @override
  String get kRideRequestHourly => 'Hourly Ride';

  @override
  String get kNoteLabel => 'Note:';

  @override
  String get kAccept => 'Accept';

  @override
  String get kReject => 'Reject';

  @override
  String get kNewRideRequest => 'New request';

  @override
  String get kNewRideRequestTitle => 'New Ride Request';

  @override
  String kRespondIn(String time) {
    return 'Respond in $time';
  }

  @override
  String get kRejectRide => 'Reject Ride';

  @override
  String get kRejectRideMessage =>
      'Are you sure you want to reject this ride request?';

  @override
  String get kYesReject => 'Yes, Reject';

  @override
  String get kRideAccepted => 'Ride accepted';

  @override
  String get kRideRejected => 'Ride request rejected';

  @override
  String get kEnroute => 'Enroute';

  @override
  String get kArrived => 'Arrived';

  @override
  String get kStartTrip => 'Start Trip';

  @override
  String get kCompleteTrip => 'Complete Trip';

  @override
  String get kCompleteTripMessage =>
      'Are you sure you want to complete this trip? The rider will be charged the final fare.';

  @override
  String get kYesComplete => 'Yes, Complete';

  @override
  String get kRideEnRouteDone => 'You\'re on your way';

  @override
  String get kRideArrivedDone => 'Marked as arrived';

  @override
  String get kRideStartedDone => 'Trip started';

  @override
  String get kRideCompletedDone => 'Trip completed';

  @override
  String get kRideUpdated => 'Ride updated';

  @override
  String get kCallRider => 'Call rider';

  @override
  String get kCouldNotCall => 'Couldn\'t start the call';

  @override
  String get kBookedOn => 'Booked On';

  @override
  String get kPickupTime => 'Pickup time';

  @override
  String get kGoToRide => 'Go to Ride';

  @override
  String get kRideComplete => 'Your ride is complete!';

  @override
  String kBookedOnDate(String date) {
    return 'Booked on: $date';
  }

  @override
  String get kRateRider => 'Rate your rider';

  @override
  String get kRateRiderMessage =>
      'Rate the rider based on your experience on this ride.';

  @override
  String kRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get kFeedbackTitle => 'Give Feedback and Suggestion';

  @override
  String get kFeedbackHint => 'Share your feedback or suggestions (optional)';

  @override
  String get kSkip => 'Skip';

  @override
  String get kSubmit => 'Submit';

  @override
  String get kRatingSubmitted => 'Thanks for your feedback';

  @override
  String get kChatWithRider => 'Chat with rider';

  @override
  String get kNoConversationsYet => 'No Conversations Yet!';

  @override
  String get kTypeMessage => 'Type a message…';

  @override
  String get kSendMessage => 'Send message';

  @override
  String get kToday => 'Today';

  @override
  String get kYesterday => 'Yesterday';

  @override
  String get kNow => 'Now';

  @override
  String get kSending => 'Sending…';

  @override
  String get kMessageNotSent => 'Not sent. Tap to retry';

  @override
  String get kOnline => 'Online';

  @override
  String get kChatPhoto => 'Photo';

  @override
  String get kSendPhoto => 'Send a photo';

  @override
  String get kMessages => 'Messages';

  @override
  String get kSearchByName => 'Search by name';

  @override
  String get kDeleteConversationTitle => 'Delete chat?';

  @override
  String get kDeleteConversationMessage =>
      'This chat will be removed from your list.';

  @override
  String get kYesDelete => 'Yes, Delete';

  @override
  String get kConversationDeleted => 'Chat deleted';

  @override
  String kUnreadCount(int count) {
    return '$count unread';
  }
}
