import 'package:flutter/widgets.dart';

import '../enums/app_role.dart';
import '../enums/distance_unit.dart';
import '../services/location_service/geo_point.dart';

/// Fixed, non-design values. App name comes from env (`EnvironmentConfig`).
@immutable
abstract final class AppConstants {
  const AppConstants._();

  /// This app (driver). The customer app sets [AppRole.customer]; shared
  /// code branches on it instead of on the package name.
  static const AppRole appRole = AppRole.driver;

  /// Messages inbox (Settings tile, conversations list, unread badge).
  /// Off this phase: the tile is hidden and its APIs (`chatSummary`,
  /// `chatUnreadCount`) are never called. In-ride chat is unaffected.
  // TODO(next-phase): set true to bring the Messages inbox back.
  static const bool messagesInboxEnabled = false;

  // Debug login: prefilled on Login in debug, non-production builds only
  // (gated by `EnvironmentConfig.debugEmail`). Empty strings turn it off.
  static const String debugEmail = 'test@yopmail.com';
  static const String debugPassword = 'Test@123';

  // Pagination
  static const int defaultPage = 1;
  static const int defaultPageSize = 20;

  /// Chat history page (`limit`; the API's default is 100).
  static const int chatPageSize = 50;

  // Active ride
  /// Metres the driver moves before the next GPS point of a trip's trail
  /// (sent on `completed` to compute the miles).
  static const double rideTrailDistanceFilter = 20;

  // Rating
  /// Stars on a rating bar (the API takes 0–5).
  static const int ratingMaxStars = 5;

  /// Lines of a multi-line text box (rating remarks).
  static const int multilineFieldLines = 3;

  /// Distance from the bottom (px) at which the next page is requested.
  static const double scrollOffset = 100;

  static const ScrollPhysics defaultScrollPhysics = BouncingScrollPhysics();

  /// Digits in an SMS code (`/api/otp/verify`).
  static const int otpLength = 4;

  /// Lines an address shows on a trip card before the ellipsis (trip
  /// details and other screens show it in full).
  static const int addressPreviewMaxLines = 2;

  /// Shows the caption chips ("PICKUP", address …) above map markers;
  /// false hides them on every map.
  static const bool showMapLabels = true;

  /// A map the user moved away fits its content again by itself after
  /// `AppMotion.mapAutoRefitDelay`; false leaves that to the refit button.
  static const bool mapAutoRefit = true;

  /// Lines the address under a map marker's label may take (1 or 2).
  static const int mapLabelAddressMaxLines = 1;

  /// Most lines the chat composer grows to before it scrolls.
  static const int chatComposerMaxLines = 3;

  /// Sent as `deviceToken` (required at sign-up) when there is no FCM token:
  /// no Firebase config for the flavor, or the token couldn't be fetched.
  static const String placeholderDeviceToken = 'pending-fcm-token';

  /// Driver document expiry dates, as the API sends and expects them
  /// (`MM-DD-YYYY`).
  static const String driverDocumentDatePattern = 'MM-dd-yyyy';

  /// Driver payout weeks (`weekString`): `Sep 28 2026 to Oct 04 2026`.
  static const String payoutWeekDatePattern = 'MMM dd yyyy';
  static const String payoutWeekSeparator = ' to ';

  /// Short dates shown in the UI: `Sep 28` and `Sep 28, 2026`.
  static const String shortDayPattern = 'MMM d';
  static const String shortDayYearPattern = 'MMM d, yyyy';

  /// How far ahead a document expiry date can be picked.
  static const int documentExpiryMaxYears = 20;

  /// iOS: tries × delay to wait for the APNs token before asking FCM.
  static const int apnsTokenAttempts = 10;
  static const Duration apnsTokenRetryDelay = Duration(milliseconds: 400);

  /// Wait before "Resend code" is enabled, and the countdown tick.
  static const Duration otpResendWait = Duration(seconds: 30);
  static const Duration countdownTick = Duration(seconds: 1);

  /// Ride offer time bar: green above the warning share of the time left,
  /// yellow down to the critical share, red below it.
  static const double offerTimeWarningFraction = 0.5;
  static const double offerTimeCriticalFraction = 0.2;

  /// How long connectivity must stay changed before the offline / online
  /// alert shows, so launch-time flaps (none → wifi) stay silent.
  static const Duration connectivityAlertDelay = Duration(seconds: 2);

  /// Timeout of the TCP reachability check to the API host.
  static const Duration reachabilityTimeout = Duration(seconds: 3);

  /// Skeleton rows shown while a list first loads.
  static const int skeletonItemCount = 2;

  // Text fields
  /// Default character limit of a text field that sets no `maxLength`
  /// of its own (no counter shown).
  static const int fieldMaxLength = 200;

  // Phone
  /// ISO code of the country the phone field starts on (see
  /// `CountryPhones.defaultCountry`).
  static const String defaultCountryIso = 'US';

  // Maps
  /// Camera zoom for a single place (street level).
  static const double mapStreetZoom = 16;

  /// Map content spanning less than this (metres) is shown at
  /// [mapStreetZoom] instead of zooming in to fit it.
  static const double mapMinFitMeters = 100;

  /// Where a map opens when the location is unknown (Manhattan).
  static const GeoPoint defaultMapCenter = GeoPoint(40.7580, -73.9855);

  /// Wait after the last keystroke before searching places.
  static const Duration placeSearchDebounce = Duration(milliseconds: 350);

  /// Characters typed before place search starts.
  static const int placeSearchMinLength = 2;

  /// Recent drop-offs kept for Choose Location's suggestions.
  static const int recentDropOffsLimit = 5;

  // Ride offers
  /// Offers remembered as already shown, so the dialog never shows one twice.
  static const int seenRideOffersLimit = 100;

  /// Android notification tag / iOS collapse id of an offer push:
  /// `offer_<bookingId>`. `rideOfferClosed` removes it by this id.
  static const String offerNotificationTagPrefix = 'offer_';

  // Booking
  /// Gap between pickup time slots (10:30 am · 11:00 am …).
  static const Duration pickupSlotInterval = Duration(minutes: 30);

  /// A ride can be scheduled no sooner than this from now.
  static const Duration pickupMinLeadTime = Duration(hours: 2);

  /// A ride can be scheduled no later than this from now.
  static const Duration pickupMaxLeadTime = Duration(days: 60);

  /// A ride can be started (Enroute) no sooner than this before pickup.
  /// Fallback only: the API sends `rideStartAllowedAt`.
  static const Duration rideStartLeadTime = Duration(minutes: 60);

  /// Hours offered for an hourly ride.
  static const List<int> bookingHourOptions = [2, 3, 4];

  /// Longest booking note (`note`, API limit).
  static const int bookingNoteMaxLength = 500;

  /// Longest rating feedback, same as the booking note.
  static const int ratingFeedbackMaxLength = 500;

  /// Longest chat message.
  static const int chatMessageMaxLength = 1000;

  /// Currency of every fare (the API sends amounts without one).
  static const String currencyCode = 'USD';

  /// Decimal places every money amount is rounded to and shown with.
  static const int currencyDecimals = 2;

  /// Unit trip distances are shown in. The API sends miles; switch to
  /// [DistanceUnit.kilometres] to show km instead.
  static const DistanceUnit distanceUnit = DistanceUnit.miles;

  /// `intl` pattern of a trip distance (`1,204.32`, `2.3`).
  static const String distancePattern = '#,##0.##';
}
