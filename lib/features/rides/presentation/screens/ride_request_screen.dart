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
import '../args/ride_args.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_extra_details.dart';
import '../widgets/ride_fare_breakdown.dart';
import '../widgets/ride_offer_countdown.dart';
import '../widgets/ride_rider_tile.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_vehicle_row.dart';
import '../widgets/ride_watch.dart';
import 'active_ride_screen.dart';
import 'ride_details_screen.dart';

/// Ride Request (design: Ride Request): route map, then everything the
/// driver checks before answering: pickup time, their earning, the rider
/// (no contact until accepted), vehicle with trip time, distance and fare,
/// the pickup / drop-off card with the rider's note and booster seat, the
/// booking choices and the fare breakdown. Then the time left to answer,
/// "Accept" and "Reject" (after a confirm). When the offer runs out it returns
/// to Upcoming Rides. On success it hands the answer to [onAnswer] (Upcoming Rides
/// updates without a refetch) and is replaced, so back returns to the list: by
/// Active Ride once accepted, or by Ride Details when rejected or while
/// another ride is under way ([hasOtherUnderway]).
class RideRequestScreen extends StatelessWidget {
  const RideRequestScreen({
    required this.ride,
    this.onAnswer,
    this.onProgress,
    this.hasOtherUnderway,
    super.key,
  });

  final Ride ride;
  final ValueChanged<RideAssignmentState>? onAnswer;

  /// Handed on to Active Ride (or Ride Details).
  final ValueChanged<Ride>? onProgress;
  final ValueGetter<bool>? hasOtherUnderway;

  static const String path = 'request';
  static const String routeName = '${RoutePaths.history}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideAssignmentCubit>(),
    child: RideAssignmentListener(
      onSuccess: (answer) {
        onAnswer?.call(answer);
        final opensActive =
            (answer.answeredRide?.canProgress ?? false) &&
            !(hasOtherUnderway?.call() ?? false);
        context.pushReplacement(
          opensActive
              ? ActiveRideScreen.routeName
              : RideDetailsScreen.routeName,
          extra: RideArgs(
            ride: answer.updatedRide ?? ride,
            onAnswer: onAnswer,
            onProgress: onProgress,
          ),
        );
      },
      // A push may change the offer, or take it away (closes the screen).
      child: RideWatch(
        ride: ride,
        builder: (_, ride) => _RideRequestView(ride: ride),
      ),
    ),
  );
}

class _RideRequestView extends StatelessWidget {
  const _RideRequestView({required this.ride});

  final Ride ride;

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
      RideRemovalReason.unavailable,
      silent: answer.isError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final colors = context.colors;
    final note = ride.note;
    final hasNote = note != null && note.isNotEmpty;
    final fareDetails = ride.fareDetails;
    final currencyCode = ride.currencyCode;
    final earning = ride.driverAmount;
    return AppScaffold(
      key: RidesWidgetKeys.requestPage,
      // Pushed screen: title beside the back button, like Ride Details.
      appBar: AppAppBar(
        title: (ride.type ?? BookingType.pointToPoint).requestTitle(l10n),
      ),
      scrollable: true,
      bottomAction:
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
                        sending == null &&
                            (ModalRoute.isCurrentOf(context) ?? true)
                        ? () => _onExpired(context)
                        : null,
                  ),
                  AppSpacing.vGapMd,
                ],
                AppButton.success(
                  key: RidesWidgetKeys.requestAcceptButton,
                  label: l10n.kAccept,
                  isLoading: sending == DriverStatus.accept,
                  onPressed: sending == null
                      ? () => context.read<RideAssignmentCubit>().accept(ride)
                      : null,
                ),
                // No gap: the link's line height already spaces it.
                AppTextLink(
                  key: RidesWidgetKeys.requestRejectLink,
                  text: l10n.kReject,
                  color: colors.error,
                  style: AppTextStyles.button,
                  onTap: sending == null ? () => _reject(context) : null,
                ),
              ],
            ),
          ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideRouteMap(key: RidesWidgetKeys.requestMap, ride: ride),
          AppSpacing.vGapMd,
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  switch (ride.shownAt) {
                    final at? => context.pickupDateTime(at),
                    null => AppStrings.emptyValue,
                  },
                  key: RidesWidgetKeys.requestDateTimeText,
                  style: text.titleMedium,
                ),
                if (earning != null && earning > 0) ...[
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
              ],
            ),
          ),
          if (ride.rider case final rider?) ...[
            AppSpacing.vGapLg,
            Text(l10n.kCustomerDetails, style: text.titleMedium),
            AppSpacing.vGapMd,
            RideRiderTile(
              key: RidesWidgetKeys.requestRiderTile,
              rider: rider,
              showMobile: false,
            ),
          ],
          AppSpacing.vGapMd,
          if (ride.vehicle case final vehicle?) ...[
            AppSectionCard(
              child: RideVehicleRow(
                key: RidesWidgetKeys.requestVehicleRow,
                name: vehicle.name ?? AppStrings.emptyValue,
                imageUrl: vehicle.imageUrl,
                fare: ride.fareTotal,
                currencyCode: currencyCode,
                minutes: ride.tripMinutes,
                miles: ride.tripMiles,
              ),
            ),
            AppSpacing.vGapMd,
          ],
          RouteCard(
            key: RidesWidgetKeys.requestRouteBox,
            pickup: ride.pickup ?? AppStrings.emptyValue,
            dropOff: ride.dropOff,
            footer: hasNote || ride.hasBoosterSeat
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasNote) ...[
                        Text(l10n.kNoteLabel, style: text.labelLarge),
                        AppSpacing.vGapXs,
                        Text(
                          note,
                          key: RidesWidgetKeys.requestNoteText,
                          style: text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (ride.hasBoosterSeat) ...[
                        if (hasNote) AppSpacing.vGapSm,
                        AppCheckbox(
                          key: RidesWidgetKeys.requestBoosterSeatCheckbox,
                          value: true,
                          // Read-only: the rider chose it.
                          onChanged: (_) {},
                          label: l10n.kIncludingKidsBoosterSeat,
                        ),
                      ],
                    ],
                  )
                : null,
          ),
          RideExtraDetails(ride: ride, showBoosterSeat: false),
          if (fareDetails != null && fareDetails.charges.isNotEmpty) ...[
            AppSpacing.vGapLg,
            Text(l10n.kFareBreakdown, style: text.titleMedium),
            AppSpacing.vGapMd,
            RideFareBreakdown(fare: fareDetails, currencyCode: currencyCode),
          ],
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}
