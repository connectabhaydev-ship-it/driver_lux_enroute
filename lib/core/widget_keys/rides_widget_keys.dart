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

  // ── Screen: Upcoming Rides | lib/features/rides/presentation/screens/upcoming_rides_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('rides_upcomingRides_page');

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

  // removed 2026-12-09: rides_upcomingRides_cancelLink_<id> (cancel moved to Ride Details)

  /// New request badge by booking id | AppToneBadge | read | added 2026-12-09
  static ValueKey<String> requestBadge(String id) =>
      ValueKey<String>('rides_upcomingRides_requestBadge_$id');

  /// Accept request by booking id | AppButton | tap | added 2026-12-09
  static ValueKey<String> acceptButton(String id) =>
      ValueKey<String>('rides_upcomingRides_acceptButton_$id');

  /// Reject request by booking id | AppButton | tap | added 2026-12-09
  static ValueKey<String> rejectButton(String id) =>
      ValueKey<String>('rides_upcomingRides_rejectButton_$id');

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

  /// Cancelled by | AppDetailRow | read | added 2026-12-09
  static const detailsCancelledByRow = ValueKey<String>(
    'rides_rideDetails_cancelledByRow',
  );

  /// Cancelled on | AppDetailRow | read | added 2026-12-09
  static const detailsCancelledAtRow = ValueKey<String>(
    'rides_rideDetails_cancelledAtRow',
  );

  /// Cancellation reason | AppDetailRow | read | added 2026-12-09
  static const detailsCancellationReasonRow = ValueKey<String>(
    'rides_rideDetails_cancellationReasonRow',
  );

  /// Rider | AppTile | read | added 2026-12-09
  static const detailsRiderTile = ValueKey<String>(
    'rides_rideDetails_riderTile',
  );

  /// Vehicle | Row | read | added 2026-12-09
  static const detailsVehicleRow = ValueKey<String>(
    'rides_rideDetails_vehicleRow',
  );

  /// Pickup / drop-off | RouteCard | read | added 2026-12-09
  static const detailsRouteBox = ValueKey<String>('rides_rideDetails_routeBox');

  /// Booking ID | AppDetailRow | read | added 2026-12-09
  static const detailsBookingIdRow = ValueKey<String>(
    'rides_rideDetails_bookingIdRow',
  );

  /// Booked hours | AppDetailRow | read | added 2026-12-09
  static const detailsHoursRow = ValueKey<String>('rides_rideDetails_hoursRow');

  /// Terminal number | AppDetailRow | read | added 2026-12-09
  static const detailsTerminalRow = ValueKey<String>(
    'rides_rideDetails_terminalRow',
  );

  /// Flight number | AppDetailRow | read | added 2026-12-09
  static const detailsFlightNumberRow = ValueKey<String>(
    'rides_rideDetails_flightNumberRow',
  );

  /// Meet & greet | AppDetailRow | read | added 2026-12-09
  static const detailsMeetAndGreetRow = ValueKey<String>(
    'rides_rideDetails_meetAndGreetRow',
  );

  /// Meet & greet name | AppDetailRow | read | added 2026-12-09
  static const detailsMeetAndGreetNameRow = ValueKey<String>(
    'rides_rideDetails_meetAndGreetNameRow',
  );

  /// Kids booster seat | AppDetailRow | read | added 2026-12-09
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

  /// Cancel Ride | AppButton | tap | added 2026-12-09
  static const detailsCancelRideButton = ValueKey<String>(
    'rides_rideDetails_cancelRideButton',
  );

  /// Fare line by fare key | AppDetailRow | read | added 2026-12-09
  static ValueKey<String> detailsFareRow(String key) =>
      ValueKey<String>('rides_rideDetails_fareRow_$key');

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

  // ── Screen: Ride Request | lib/features/rides/presentation/screens/ride_request_screen.dart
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

  /// Rider | RideRiderTile | read | added 2026-12-09
  static const requestRiderTile = ValueKey<String>(
    'rides_rideRequest_riderTile',
  );

  /// Vehicle and fare | RideVehicleRow | read | added 2026-12-09
  static const requestVehicleRow = ValueKey<String>(
    'rides_rideRequest_vehicleRow',
  );

  /// Pickup / drop-off | RouteCard | read | added 2026-12-09
  static const requestRouteBox = ValueKey<String>('rides_rideRequest_routeBox');

  /// Rider's note | Text | read | added 2026-12-09
  static const requestNoteText = ValueKey<String>('rides_rideRequest_noteText');

  /// Kids booster seat | AppCheckbox | read | added 2026-12-09
  static const requestBoosterSeatCheckbox = ValueKey<String>(
    'rides_rideRequest_boosterSeatCheckbox',
  );

  /// Accept | AppButton | tap | added 2026-12-09
  static const requestAcceptButton = ValueKey<String>(
    'rides_rideRequest_acceptButton',
  );

  /// Reject | AppTextLink | tap | added 2026-12-09
  static const requestRejectLink = ValueKey<String>(
    'rides_rideRequest_rejectLink',
  );
}
