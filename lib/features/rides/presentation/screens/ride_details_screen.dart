import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../args/ride_args.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/cancel_ride_link.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_extra_details.dart';
import '../widgets/ride_fare_breakdown.dart';
import '../widgets/ride_rider_tile.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_start_gate.dart';
import '../widgets/ride_vehicle_row.dart';
import '../widgets/ride_watch.dart';
import 'active_ride_screen.dart';

/// Ride Details (no driver design yet; built after the customer's Trip
/// Details): route map, pickup time and status (who cancelled, under it),
/// the rider, vehicle and route, the booking choices, notes, fare breakdown
/// and "Cancel Ride" while the ride can still be given up (not once the
/// driver rejected or cancelled it). A cancelled ride hands the answer to
/// [onAnswer] (the list removes it without a refetch), then pops. An
/// accepted ride that can still move on has "Go to Ride", which replaces
/// this screen with Active Ride (its steps reach the list via [onProgress]).
class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({
    required this.ride,
    this.onAnswer,
    this.onProgress,
    super.key,
  });

  final Ride ride;
  final ValueChanged<RideAssignmentState>? onAnswer;
  final ValueChanged<Ride>? onProgress;

  static const String path = 'details';
  static const String routeName = '${RoutePaths.history}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideAssignmentCubit>(),
    child: RideAssignmentListener(
      onSuccess: (answer) {
        onAnswer?.call(answer);
        Navigator.maybePop(context);
      },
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
    final currencyCode = ride.currencyCode;
    return AppScaffold(
      key: RidesWidgetKeys.detailsPage,
      appBar: AppAppBar(title: l10n.kTripDetails),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideRouteMap(key: RidesWidgetKeys.detailsMap, ride: ride),
          AppSpacing.vGapMd,
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  switch (ride.shownAt) {
                    final at? => context.pickupDateTime(at),
                    null => AppStrings.emptyValue,
                  },
                  key: RidesWidgetKeys.detailsDateTimeText,
                  style: text.titleMedium,
                ),
                if (status != null) ...[
                  AppSpacing.vGapXs,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppStatusLabel(
                        key: RidesWidgetKeys.detailsStatusLabel,
                        text: status.label(l10n),
                        tone: status.tone,
                        style: text.titleMedium,
                      ),
                      if (ride.showsOverdue)
                        AppToneBadge(
                          key: RidesWidgetKeys.detailsOverdueBadge,
                          label: l10n.kOverdue,
                          tone: AppTone.warning,
                        ),
                    ],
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
          ),
          if (ride.rider case final rider?
              when status?.showsRiderDetails ?? false) ...[
            AppSpacing.vGapLg,
            Text(l10n.kCustomerDetails, style: text.titleMedium),
            AppSpacing.vGapMd,
            RideRiderTile(key: RidesWidgetKeys.detailsRiderTile, rider: rider),
            // A titled section ends: the next section starts a full gap down.
            AppSpacing.vGapLg,
          ] else
            AppSpacing.vGapMd,
          if (ride.vehicle case final vehicle?) ...[
            AppSectionCard(
              child: RideVehicleRow(
                key: RidesWidgetKeys.detailsVehicleRow,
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
            key: RidesWidgetKeys.detailsRouteBox,
            pickup: ride.pickup ?? AppStrings.emptyValue,
            dropOff: ride.dropOff,
          ),
          RideExtraDetails(ride: ride),
          if (ride.note case final note? when note.isNotEmpty) ...[
            AppSpacing.vGapLg,
            Text(l10n.kNotesTitle, style: text.titleMedium),
            AppSpacing.vGapMd,
            AppSectionCard(
              child: Text(
                note,
                key: RidesWidgetKeys.detailsNotesText,
                style: text.bodyMedium,
              ),
            ),
          ],
          if (fareDetails != null && fareDetails.charges.isNotEmpty) ...[
            AppSpacing.vGapLg,
            Text(l10n.kFareBreakdown, style: text.titleMedium),
            AppSpacing.vGapMd,
            RideFareBreakdown(fare: fareDetails, currencyCode: currencyCode),
          ],
          if (ride.canProgress) ...[
            AppSpacing.vGapLg,
            RideStartGate(
              ride: ride,
              hintKey: RidesWidgetKeys.detailsStartAtText,
              builder: (context, canStart) => AppButton.primary(
                key: RidesWidgetKeys.detailsGoToRideButton,
                label: l10n.kGoToRide,
                onPressed: canStart
                    ? () => context.pushReplacement(
                        ActiveRideScreen.routeName,
                        extra: args,
                      )
                    : null,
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
    );
  }
}
