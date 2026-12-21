import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_update.dart';
import '../args/ride_args.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/cancel_ride_link.dart';
import '../widgets/ride_airport_card.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_contact_actions.dart';
import '../widgets/ride_fare_breakdown.dart';
import '../widgets/ride_offer_countdown.dart';
import '../widgets/ride_overview_card.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_start_gate.dart';
import '../widgets/ride_status_label.dart';
import '../widgets/ride_trip_card.dart';
import '../widgets/ride_watch.dart';
import 'active_ride_screen.dart';

/// Ride Details (no driver design yet; built after the customer's Trip
/// Details): route map, pickup time and status (who cancelled, under it),
/// the rider, vehicle and route, the booking choices, notes, airport details,
/// fare breakdown and "Cancel Ride" while the ride can still be given up (not
/// once the driver rejected or cancelled it). A cancelled ride hands the
/// answer to [onAnswer] (the list removes it without a refetch), then pops.
/// An accepted ride that can still move on has "Go to Ride", which replaces
/// this screen with Active Ride (its steps reach the list via [onProgress]).
///
/// An open offer ([Ride.isRequest]) shows the same page with the booking
/// type as title, the driver's earning, the rider's name only (no contact)
/// and, pinned at the bottom, the time left to answer, "Accept" and "Reject"
/// (after a confirm). When the offer runs out it returns to Upcoming Rides.
/// On an answer it hands it to [onAnswer] and is replaced: by Active Ride once
/// accepted, else (rejected, or while another ride is under way:
/// [hasOtherUnderway]) by this screen with the answered ride.
class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({
    required this.ride,
    this.onAnswer,
    this.onProgress,
    this.hasOtherUnderway,
    super.key,
  });

  final Ride ride;
  final ValueChanged<RideAssignmentState>? onAnswer;
  final ValueChanged<Ride>? onProgress;
  final ValueGetter<bool>? hasOtherUnderway;

  static const String path = 'details';
  static const String routeName = '${RoutePaths.history}/$path';

  /// An answered offer moves on; anything else (a cancel) closes the screen.
  void _onSuccess(BuildContext context, RideAssignmentState answer) {
    onAnswer?.call(answer);
    if (!ride.isRequest) {
      Navigator.maybePop(context);
      return;
    }
    final opensActive =
        (answer.answeredRide?.canGoToRide ?? false) &&
        !(hasOtherUnderway?.call() ?? false);
    context.pushReplacement(
      opensActive ? ActiveRideScreen.routeName : RideDetailsScreen.routeName,
      extra: RideArgs(
        ride: answer.updatedRide ?? ride,
        onAnswer: onAnswer,
        onProgress: onProgress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideAssignmentCubit>(),
    child: RideAssignmentListener(
      onSuccess: (answer) => _onSuccess(context, answer),
      announceOfferGone: false,
      // A push may change the ride, or take it away (closes the screen).
      child: RideWatch(
        ride: ride,
        builder: (_, ride) => _RideDetailsView(
          args: RideArgs(
            ride: ride,
            onAnswer: onAnswer,
            onProgress: onProgress,
          ),
        ),
      ),
    ),
  );
}

class _RideDetailsView extends StatelessWidget {
  const _RideDetailsView({required this.args});

  /// The ride, and the list callbacks handed on to Active Ride.
  final RideArgs args;

  Ride get ride => args.ride;

  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<RideAssignmentCubit>();
    if (!await confirmCancelRide(context)) return;
    await cubit.cancel(ride);
  }

  Future<void> _reject(BuildContext context) async {
    final cubit = context.read<RideAssignmentCubit>();
    if (!await confirmRejectRide(context)) return;
    await cubit.reject(ride);
  }

  /// The offer ran out. A failed answer has already said why.
  void _onExpired(BuildContext context) {
    final answer = context.read<RideAssignmentCubit>().state.apiStatus;
    // Answered in time: another screen is replacing this one.
    if (answer.isSuccess) return;
    RideWatch.leave(
      context,
      RideRemoved(ride.id, RideRemovalReason.expired),
      silent: answer.isError,
    );
  }

  /// An open offer: the time left, "Accept" and the red "Reject" link.
  Widget _offerActions(BuildContext context) =>
      BlocSelector<RideAssignmentCubit, RideAssignmentState, DriverStatus?>(
        selector: (state) => state.sendingFor(ride.id),
        builder: (context, sending) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ride.dispatch.offer case final offer?) ...[
              RideOfferCountdown(
                offer: offer,
                textKey: RidesWidgetKeys.requestCountdownText,
                // Under another screen or dialog (e.g. a new offer) it
                // waits, so leaving never closes that one.
                onExpired:
                    sending == null && (ModalRoute.isCurrentOf(context) ?? true)
                    ? () => _onExpired(context)
                    : null,
              ),
              AppSpacing.vGapMd,
            ],
            AppButton.success(
              key: RidesWidgetKeys.requestAcceptButton,
              label: context.l10n.kAccept,
              isLoading: sending == DriverStatus.accept,
              onPressed: sending == null
                  ? () => context.read<RideAssignmentCubit>().accept(ride)
                  : null,
            ),
            // No gap: the link's line height already spaces it.
            AppTextLink(
              key: RidesWidgetKeys.requestRejectLink,
              text: context.l10n.kReject,
              color: context.colors.error,
              style: AppTextStyles.button,
              onTap: sending == null ? () => _reject(context) : null,
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final status = ride.tripStatus;
    final isRejected = status == TripStatus.rejected;
    // When the driver rejected (their own answer), else when it was cancelled.
    final endedAt = isRejected
        ? ride.dispatch.driverStatusModifiedAt ?? ride.cancellation.cancelledAt
        : ride.cancellation.cancelledAt;
    final cancellation = ride.cancellation;
    final fareDetails = ride.fareDetails;
    // An open offer keeps its own Appium keys.
    final isOffer = ride.isRequest;
    final earning = ride.driverAmount;
    final currencyCode = ride.currencyCode;
    return AppScaffold(
      key: isOffer ? RidesWidgetKeys.requestPage : RidesWidgetKeys.detailsPage,
      appBar: AppAppBar(
        title: isOffer
            ? (ride.type ?? BookingType.pointToPoint).requestTitle(l10n)
            : l10n.kTripDetails,
      ),
      scrollable: true,
      bottomAction: isOffer ? _offerActions(context) : null,
      // The map and the vehicle row share one pickup → drop-off route.
      body: RideRouteScope(
        ride: ride,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RideRouteMap(
              key: isOffer
                  ? RidesWidgetKeys.requestMap
                  : RidesWidgetKeys.detailsMap,
              ride: ride,
            ),
            AppSpacing.vGapMd,
            // Rider details (with chat and call) only while the ride is ongoing;
            // an open offer shows the name and photo only.
            RideOverviewCard(
              ride: ride,
              showRider: isOffer || (status?.showsRiderDetails ?? false),
              estimateFromRoute: true,
              riderKey: isOffer
                  ? RidesWidgetKeys.requestRiderTile
                  : RidesWidgetKeys.detailsRiderTile,
              vehicleKey: isOffer
                  ? RidesWidgetKeys.requestVehicleRow
                  : RidesWidgetKeys.detailsVehicleRow,
              bookingIdKey: RidesWidgetKeys.detailsBookingIdRow,
              bookedOnKey: RidesWidgetKeys.detailsBookedOnRow,
              riderActions: switch (ride.rider) {
                final rider? when !isOffer => rideContactActions(
                  context,
                  rider,
                  chatKey: RidesWidgetKeys.detailsChatButton,
                  chatBadgeKey: RidesWidgetKeys.detailsChatUnreadBadge,
                  callKey: RidesWidgetKeys.detailsCallButton,
                ),
                _ => const [],
              },
            ),
            AppSpacing.vGapMd,
            RideTripCard(
              key: isOffer
                  ? RidesWidgetKeys.requestRouteBox
                  : RidesWidgetKeys.detailsRouteBox,
              ride: ride,
              dateTimeKey: isOffer
                  ? RidesWidgetKeys.requestDateTimeText
                  : RidesWidgetKeys.detailsDateTimeText,
              noteKey: isOffer
                  ? RidesWidgetKeys.requestNoteText
                  : RidesWidgetKeys.detailsNotesText,
              boosterSeatKey: isOffer
                  ? RidesWidgetKeys.requestBoosterSeatCheckbox
                  : RidesWidgetKeys.detailsBoosterSeatRow,
              showAirportDetails: false,
              details: [
                if (status != null) ...[
                  AppSpacing.vGapXs,
                  RideStatusLabel(
                    status: status,
                    style: text.titleMedium,
                    overdue: ride.showsOverdue,
                    labelKey: RidesWidgetKeys.detailsStatusLabel,
                    overdueKey: RidesWidgetKeys.detailsOverdueBadge,
                  ),
                ],
                if (isOffer && earning != null && earning > 0) ...[
                  AppSpacing.vGapSmd,
                  AppDetailRow(
                    key: RidesWidgetKeys.requestEarningRow,
                    label: l10n.kYourEarning,
                    value: CurrencyUtils.format(
                      earning,
                      currencyCode: currencyCode,
                    ),
                  ),
                ],
                if (isRejected || (ride.status?.isCancelled ?? false)) ...[
                  // A rejected ride is the driver's own answer: no "by" row.
                  if (!isRejected)
                    if (cancellation.cancelledBy case final by?) ...[
                      AppSpacing.vGapSmd,
                      AppDetailRow(
                        key: RidesWidgetKeys.detailsCancelledByRow,
                        label: l10n.kCancelledBy,
                        value: by.label(l10n),
                      ),
                    ],
                  if (endedAt case final at?) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: RidesWidgetKeys.detailsCancelledAtRow,
                      label: isRejected ? l10n.kRejectedOn : l10n.kCancelledOn,
                      value: context.pickupDateTime(at),
                    ),
                  ],
                  if (cancellation.reason case final reason?
                      when reason.isNotEmpty) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: RidesWidgetKeys.detailsCancellationReasonRow,
                      label: l10n.kCancellationReason,
                      value: reason,
                    ),
                  ],
                ],
              ],
            ),
            if (RideAirportCard.hasAny(ride)) ...[
              AppSpacing.vGapLg,
              Text(l10n.kAirportDetails, style: text.titleMedium),
              AppSpacing.vGapMd,
              RideAirportCard(
                key: RidesWidgetKeys.detailsAirportCard,
                ride: ride,
              ),
            ],
            if (fareDetails != null && fareDetails.charges.isNotEmpty) ...[
              AppSpacing.vGapLg,
              Text(l10n.kFareBreakdown, style: text.titleMedium),
              AppSpacing.vGapMd,
              RideFareBreakdown(
                fare: fareDetails,
                currencyCode: currencyCode,
                totalLabel: ride.tripStatus == TripStatus.completed
                    ? l10n.kTotalPaid
                    : null,
              ),
            ],
            if (ride.canProgress) ...[
              AppSpacing.vGapLg,
              RideStartGate(
                ride: ride,
                hintKey: RidesWidgetKeys.detailsStartAtText,
                // Locked while a cancel is being sent (opposite action).
                builder: (context, canStart) =>
                    BlocSelector<
                      RideAssignmentCubit,
                      RideAssignmentState,
                      bool
                    >(
                      selector: (state) => state.apiStatus.isLoading,
                      builder: (context, cancelling) => AppButton.primary(
                        key: RidesWidgetKeys.detailsGoToRideButton,
                        label: l10n.kGoToRide,
                        onPressed: canStart && !cancelling
                            ? () => context.pushReplacement(
                                ActiveRideScreen.routeName,
                                extra: args,
                              )
                            : null,
                      ),
                    ),
              ),
            ],
            if (status?.canCancel ?? false) ...[
              // No gap under Go to Ride: the link's line height already spaces it.
              if (!ride.canProgress) AppSpacing.vGapLg,
              CancelRideLink(
                linkKey: RidesWidgetKeys.detailsCancelRideButton,
                label: l10n.kCancelRide,
                onTap: () => _cancel(context),
              ),
            ],
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
