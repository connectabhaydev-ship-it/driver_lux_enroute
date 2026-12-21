import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the rides feature (`lib/features/rides`). Every value starts with `rides_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class RidesWidgetKeys {
  const RidesWidgetKeys._();

  // ══ Feature: Rides

  // ── Screen: Upcoming Rides | lib/features/rides/presentation/widgets/upcoming_rides_list.dart
  // removed 2026-12-11: rides_upcomingRides_page (now History's Upcoming tab: history_history_page)

  /// Scrollable content | CustomScrollView | scroll | added 2026-12-09
  static const scrollView = ValueKey<String>('rides_upcomingRides_scrollView');

  /// No upcoming rides | AppEmptyState | read | added 2026-12-09
  static const emptyState = ValueKey<String>('rides_upcomingRides_emptyState');

  /// Ride card by booking id | RideSummaryCard | tap, read | added 2026-12-09
  static ValueKey<String> rideCard(String id) =>
      ValueKey<String>('rides_upcomingRides_rideCard_$id');

  /// View ride details link by booking id | AppTextLink | tap | added 2026-12-09
  static ValueKey<String> viewDetailsLink(String id) =>
      ValueKey<String>('rides_upcomingRides_viewDetailsLink_$id');

  /// Ride status by booking id | AppStatusLabel | read | added 2026-12-14
  static ValueKey<String> statusLabel(String id) =>
      ValueKey<String>('rides_upcomingRides_statusLabel_$id');

  /// "Overdue" chip by booking id | AppToneBadge | read | added 2026-12-14
  static ValueKey<String> overdueBadge(String id) =>
      ValueKey<String>('rides_upcomingRides_overdueBadge_$id');

  // removed 2026-12-09: rides_upcomingRides_cancelLink_<id> (cancel moved to Ride Details)

  /// New request badge by booking id | AppToneBadge | read | added 2026-12-09
  static ValueKey<String> requestBadge(String id) =>
      ValueKey<String>('rides_upcomingRides_requestBadge_$id');

  /// Time left to answer by booking id | Text | read | added 2026-12-11
  static ValueKey<String> requestCardCountdownText(String id) =>
      ValueKey<String>('rides_upcomingRides_countdownText_$id');

  /// Accept request by booking id | AppButton | tap | added 2026-12-09
  static ValueKey<String> acceptButton(String id) =>
      ValueKey<String>('rides_upcomingRides_acceptButton_$id');

  /// Reject request by booking id | AppTextLink | tap | added 2026-12-09
  static ValueKey<String> rejectButton(String id) =>
      ValueKey<String>('rides_upcomingRides_rejectButton_$id');

  // ── Screen: Ongoing Rides | lib/features/rides/presentation/screens/ongoing_rides_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-15
  static const ongoingPage = ValueKey<String>('rides_ongoingRides_page');

  /// Scrollable content | CustomScrollView | scroll | added 2026-12-15
  static const ongoingScrollView = ValueKey<String>(
    'rides_ongoingRides_scrollView',
  );

  /// No ongoing rides | AppEmptyState | read | added 2026-12-15
  static const ongoingEmptyState = ValueKey<String>(
    'rides_ongoingRides_emptyState',
  );

  /// Ride card by booking id, opens Active Ride | RideSummaryCard | tap, read | added 2026-12-15
  static ValueKey<String> ongoingRideCard(String id) =>
      ValueKey<String>('rides_ongoingRides_rideCard_$id');

  // ── Screen: Ride Details | lib/features/rides/presentation/screens/ride_details_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const detailsPage = ValueKey<String>('rides_rideDetails_page');

  /// Route map | RideRouteMap | read | added 2026-12-09
  static const detailsMap = ValueKey<String>('rides_rideDetails_map');

  /// Pickup date and time | Text | read | added 2026-12-09
  static const detailsDateTimeText = ValueKey<String>(
    'rides_rideDetails_dateTimeText',
  );

  /// Ride status | AppStatusLabel | read | added 2026-12-09
  static const detailsStatusLabel = ValueKey<String>(
    'rides_rideDetails_statusLabel',
  );

  /// "Overdue" chip | AppToneBadge | read | added 2026-12-14
  static const detailsOverdueBadge = ValueKey<String>(
    'rides_rideDetails_overdueBadge',
  );

  /// Cancelled by | AppDetailRow | read | added 2026-12-09
  static const detailsCancelledByRow = ValueKey<String>(
    'rides_rideDetails_cancelledByRow',
  );

  /// Cancelled on / Rejected on | AppDetailRow | read | added 2026-12-09
  static const detailsCancelledAtRow = ValueKey<String>(
    'rides_rideDetails_cancelledAtRow',
  );

  /// Cancellation reason | AppDetailRow | read | added 2026-12-09
  static const detailsCancellationReasonRow = ValueKey<String>(
    'rides_rideDetails_cancellationReasonRow',
  );

  /// Rider | RideRiderHeader | read | added 2026-12-09
  static const detailsRiderTile = ValueKey<String>(
    'rides_rideDetails_riderTile',
  );

  /// Chat with rider | AppCircleButton | tap | added 2026-12-14
  static const detailsChatButton = ValueKey<String>(
    'rides_rideDetails_chatButton',
  );

  /// Unread messages from the rider on the chat button | ChatUnreadBadge | read | added 2026-12-21
  static const detailsChatUnreadBadge = ValueKey<String>(
    'rides_rideDetails_chatUnreadBadge',
  );

  /// Call rider | AppCircleButton | tap | added 2026-12-14
  static const detailsCallButton = ValueKey<String>(
    'rides_rideDetails_callButton',
  );

  /// Vehicle | Row | read | added 2026-12-09
  static const detailsVehicleRow = ValueKey<String>(
    'rides_rideDetails_vehicleRow',
  );

  /// Trip card (time, stops, note) | RideTripCard | read | added 2026-12-09
  static const detailsRouteBox = ValueKey<String>('rides_rideDetails_routeBox');

  /// Booking ID | Text.rich | read | added 2026-12-09
  static const detailsBookingIdRow = ValueKey<String>(
    'rides_rideDetails_bookingIdRow',
  );

  /// "Booked On: …" below the booking ID | Text.rich | read | added 2026-12-14
  static const detailsBookedOnRow = ValueKey<String>(
    'rides_rideDetails_bookedOnRow',
  );

  // removed 2026-12-14: rides_rideDetails_hoursRow (booked hours moved into the date line)

  /// Airport details | AppSectionCard | read | added 2026-12-14
  static const detailsAirportCard = ValueKey<String>(
    'rides_rideDetails_airportCard',
  );

  /// Terminal number | Text (trip card) | read | added 2026-12-09
  static const detailsTerminalRow = ValueKey<String>(
    'rides_rideDetails_terminalRow',
  );

  /// Flight number | Text (trip card) | read | added 2026-12-09
  static const detailsFlightNumberRow = ValueKey<String>(
    'rides_rideDetails_flightNumberRow',
  );

  /// Meet & greet | AppCheckbox | read | added 2026-12-09
  static const detailsMeetAndGreetRow = ValueKey<String>(
    'rides_rideDetails_meetAndGreetRow',
  );

  /// Meet & greet name | Text (trip card) | read | added 2026-12-09
  static const detailsMeetAndGreetNameRow = ValueKey<String>(
    'rides_rideDetails_meetAndGreetNameRow',
  );

  /// Kids booster seat | AppCheckbox | read | added 2026-12-09
  static const detailsBoosterSeatRow = ValueKey<String>(
    'rides_rideDetails_boosterSeatRow',
  );

  /// Notes | Text | read | added 2026-12-09
  static const detailsNotesText = ValueKey<String>(
    'rides_rideDetails_notesText',
  );

  /// Fare subtotal | AppDetailRow | read | added 2026-12-09
  static const detailsFareSubtotalRow = ValueKey<String>(
    'rides_rideDetails_fareSubtotalRow',
  );

  /// Fare total | AppDetailRow | read | added 2026-12-09
  static const detailsFareTotalRow = ValueKey<String>(
    'rides_rideDetails_fareTotalRow',
  );

  /// Cancel Ride | AppTextLink | tap | added 2026-12-09
  static const detailsCancelRideButton = ValueKey<String>(
    'rides_rideDetails_cancelRideButton',
  );

  /// Fare line by fare key | AppDetailRow | read | added 2026-12-09
  static ValueKey<String> detailsFareRow(String key) =>
      ValueKey<String>('rides_rideDetails_fareRow_$key');

  /// Go to Ride (opens Active Ride) | AppButton | tap | added 2026-12-09
  static const detailsGoToRideButton = ValueKey<String>(
    'rides_rideDetails_goToRideButton',
  );

  /// "You can start at 1:30 PM" under a disabled Go to Ride | Text | read | added 2026-12-14
  static const detailsStartAtText = ValueKey<String>(
    'rides_rideDetails_startAtText',
  );

  // ── Screen: Cancel ride dialog | lib/features/rides/presentation/widgets/cancel_ride_dialog.dart
  /// Dialog root | AppDialog | wait | added 2026-12-09
  static const cancelDialog = ValueKey<String>('rides_cancelRide_dialog');

  /// Yes, Cancel | AppButton | tap | added 2026-12-09
  static const cancelConfirmButton = ValueKey<String>(
    'rides_cancelRide_confirmButton',
  );

  // ── Screen: Reject ride dialog | lib/features/rides/presentation/widgets/cancel_ride_dialog.dart
  /// Dialog root | AppDialog | wait | added 2026-12-09
  static const rejectDialog = ValueKey<String>('rides_rejectRide_dialog');

  /// Yes, Reject | AppButton | tap | added 2026-12-09
  static const rejectConfirmButton = ValueKey<String>(
    'rides_rejectRide_confirmButton',
  );

  // ── Screen: Ride Request (Ride Details, open offer) | lib/features/rides/presentation/screens/ride_details_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const requestPage = ValueKey<String>('rides_rideRequest_page');

  /// Route map | RideRouteMap | read | added 2026-12-09
  static const requestMap = ValueKey<String>('rides_rideRequest_map');

  /// Pickup date & time | Text | read | added 2026-12-09
  static const requestDateTimeText = ValueKey<String>(
    'rides_rideRequest_dateTimeText',
  );

  /// Driver's earning | AppDetailRow | read | added 2026-12-09
  static const requestEarningRow = ValueKey<String>(
    'rides_rideRequest_earningRow',
  );

  /// Rider | RideRiderHeader | read | added 2026-12-09
  static const requestRiderTile = ValueKey<String>(
    'rides_rideRequest_riderTile',
  );

  /// Vehicle and fare | RideVehicleRow | read | added 2026-12-09
  static const requestVehicleRow = ValueKey<String>(
    'rides_rideRequest_vehicleRow',
  );

  /// Trip card (time, stops, note) | RideTripCard | read | added 2026-12-09
  static const requestRouteBox = ValueKey<String>('rides_rideRequest_routeBox');

  /// Rider's note | Text | read | added 2026-12-09
  static const requestNoteText = ValueKey<String>('rides_rideRequest_noteText');

  /// Kids booster seat | AppCheckbox | read | added 2026-12-09
  static const requestBoosterSeatCheckbox = ValueKey<String>(
    'rides_rideRequest_boosterSeatCheckbox',
  );

  /// Time left to answer | Text | read | added 2026-12-11
  static const requestCountdownText = ValueKey<String>(
    'rides_rideRequest_countdownText',
  );

  /// Accept | AppButton | tap | added 2026-12-09
  static const requestAcceptButton = ValueKey<String>(
    'rides_rideRequest_acceptButton',
  );

  /// Reject | AppTextLink | tap | added 2026-12-09
  static const requestRejectLink = ValueKey<String>(
    'rides_rideRequest_rejectLink',
  );

  // ── Screen: Active Ride | lib/features/rides/presentation/screens/active_ride_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const activePage = ValueKey<String>('rides_activeRide_page');

  /// Map with route and driver position | AppMap | read | added 2026-12-09
  static const activeMap = ValueKey<String>('rides_activeRide_map');

  /// Ride type title | Text | read | added 2026-12-09
  static const activeTitleText = ValueKey<String>('rides_activeRide_titleText');

  /// Rider photo, name and rating | RideRiderHeader | read | added 2026-12-09
  static const activeRiderHeader = ValueKey<String>(
    'rides_activeRide_riderHeader',
  );

  /// Chat with rider | AppCircleButton | tap | added 2026-12-09
  static const activeChatButton = ValueKey<String>(
    'rides_activeRide_chatButton',
  );

  /// Unread messages from the rider on the chat button | ChatUnreadBadge | read | added 2026-12-21
  static const activeChatUnreadBadge = ValueKey<String>(
    'rides_activeRide_chatUnreadBadge',
  );

  /// Call rider | AppCircleButton | tap | added 2026-12-09
  static const activeCallButton = ValueKey<String>(
    'rides_activeRide_callButton',
  );

  /// Booking ID | Text | read | added 2026-12-09
  static const activeBookingIdText = ValueKey<String>(
    'rides_activeRide_bookingIdText',
  );

  /// Booked on | Text | read | added 2026-12-09
  static const activeBookedOnText = ValueKey<String>(
    'rides_activeRide_bookedOnText',
  );

  /// Pickup time | AppDetailRow | read | added 2026-12-09
  static const activePickupTimeRow = ValueKey<String>(
    'rides_activeRide_pickupTimeRow',
  );

  /// Pickup and drop-off | RouteCard | read | added 2026-12-09
  static const activeRouteBox = ValueKey<String>('rides_activeRide_routeBox');

  /// Open directions in Google Maps | AppCircleButton | tap | added 2026-12-12
  static const activeOpenInMapsButton = ValueKey<String>(
    'rides_activeRide_openInMapsButton',
  );

  /// Next step (Enroute / Arrived / Start Ride / Complete Ride) | AppButton | tap, read | added 2026-12-09
  static const activeStepButton = ValueKey<String>(
    'rides_activeRide_stepButton',
  );

  /// "You can start at 1:30 PM" under a disabled Enroute | Text | read | added 2026-12-14
  static const activeStartAtText = ValueKey<String>(
    'rides_activeRide_startAtText',
  );

  /// Cancel ride | AppTextLink | tap | added 2026-12-09
  static const activeCancelLink = ValueKey<String>(
    'rides_activeRide_cancelLink',
  );

  // ── Screen: Ride offer dialog | lib/features/rides/presentation/widgets/ride_offer_dialog.dart
  /// Dialog root | RideOfferDialog | wait | added 2026-12-11
  static const offerDialog = ValueKey<String>('rides_rideOffer_dialog');

  /// Close | AppCircleButton | tap | added 2026-12-11
  static const offerCloseButton = ValueKey<String>(
    'rides_rideOffer_closeButton',
  );

  /// Pickup date and time | Text | read | added 2026-12-11
  static const offerDateTimeText = ValueKey<String>(
    'rides_rideOffer_dateTimeText',
  );

  /// Pickup and drop-off | RouteCard | read | added 2026-12-11
  static const offerRouteBox = ValueKey<String>('rides_rideOffer_routeBox');

  /// Your earning | AppDetailRow | read | added 2026-12-11
  static const offerEarningRow = ValueKey<String>('rides_rideOffer_earningRow');

  /// Vehicle, trip and fare | RideVehicleRow | read | added 2026-12-11
  static const offerVehicleRow = ValueKey<String>('rides_rideOffer_vehicleRow');

  /// Time left to answer | Text | read | added 2026-12-11
  static const offerCountdownText = ValueKey<String>(
    'rides_rideOffer_countdownText',
  );

  /// Reject | DeclineRideLink | tap | added 2026-12-11
  static const offerRejectButton = ValueKey<String>(
    'rides_rideOffer_rejectButton',
  );

  /// Accept | AppButton | tap | added 2026-12-11
  static const offerAcceptButton = ValueKey<String>(
    'rides_rideOffer_acceptButton',
  );

  // ── Screen: Complete trip dialog | lib/features/rides/presentation/screens/active_ride_screen.dart
  /// Dialog root | AppDialog | wait | added 2026-12-09
  static const completeTripDialog = ValueKey<String>(
    'rides_completeTrip_dialog',
  );

  /// Yes, Complete | AppButton | tap | added 2026-12-09
  static const completeTripConfirmButton = ValueKey<String>(
    'rides_completeTrip_confirmButton',
  );

  // ── Screen: Rate Rider | lib/features/rides/presentation/screens/rate_rider_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const ratePage = ValueKey<String>('rides_rateRider_page');

  /// App bar (Rate your rider) | AppAppBar | read | added 2026-12-10
  static const rateAppBar = ValueKey<String>('rides_rateRider_appBar');

  /// Skip | AppTextLink | tap | added 2026-12-09
  static const rateSkipLink = ValueKey<String>('rides_rateRider_skipLink');

  /// Your ride is complete! | Text | read | added 2026-12-09
  static const rateTitleText = ValueKey<String>('rides_rateRider_titleText');

  /// Booked on | Text | read | added 2026-12-09
  static const rateBookedOnText = ValueKey<String>(
    'rides_rateRider_bookedOnText',
  );

  /// Stars | AppRatingBar | tap | added 2026-12-09
  static const rateRatingBar = ValueKey<String>('rides_rateRider_ratingBar');

  /// Rider photo, name and rating | RideRiderHeader | read | added 2026-12-09
  static const rateRiderHeader = ValueKey<String>(
    'rides_rateRider_riderHeader',
  );

  /// Feedback | CustomFormField | type | added 2026-12-09
  static const rateRemarksField = ValueKey<String>(
    'rides_rateRider_remarksField',
  );

  /// Submit | AppButton | tap | added 2026-12-09
  static const rateSubmitButton = ValueKey<String>(
    'rides_rateRider_submitButton',
  );
}
