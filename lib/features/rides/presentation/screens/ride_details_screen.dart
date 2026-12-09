import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_extra_details.dart';
import '../widgets/ride_fare_breakdown.dart';
import '../widgets/ride_rider_tile.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_vehicle_row.dart';
import 'upcoming_rides_screen.dart';

/// Ride Details (no driver design yet; built after the customer's Trip
/// Details): route map, pickup time and status (who cancelled, under it),
/// the rider, vehicle and route, the booking choices, notes, fare breakdown
/// and "Cancel Ride" while the ride can still be given up (not once the
/// driver rejected or cancelled it). A cancelled ride hands the answer to
/// [onAnswer] (the list removes it without a refetch), then pops.
class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({required this.ride, this.onAnswer, super.key});

  final Ride ride;
  final ValueChanged<RideAssignmentState>? onAnswer;

  static const String path = 'details';
  static const String routeName = '${UpcomingRidesScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideAssignmentCubit>(),
    child: RideAssignmentListener(
      onSuccess: (answer) {
        onAnswer?.call(answer);
        Navigator.maybePop(context);
      },
      child: _RideDetailsView(ride: ride),
    ),
  );
}

class _RideDetailsView extends StatelessWidget {
  const _RideDetailsView({required this.ride});

  final Ride ride;

  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<RideAssignmentCubit>();
    if (!await confirmCancelRide(context)) return;
    await cubit.cancel(ride);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final status = ride.status?.tripStatus;
    final cancellation = ride.cancellation;
    final fareDetails = ride.fareDetails;
    final currencyCode =
        fareDetails?.currency?.toUpperCase() ?? AppConstants.currencyCode;
    return AppScaffold(
      key: RidesWidgetKeys.detailsPage,
      appBar: AppAppBar(title: l10n.kTripDetails),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapSm,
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
                  AppStatusLabel(
                    key: RidesWidgetKeys.detailsStatusLabel,
                    text: status.label(l10n),
                    tone: status.tone,
                    style: text.titleMedium,
                  ),
                ],
                if (ride.status?.isCancelled ?? false) ...[
                  if (cancellation.cancelledBy case final by?) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: RidesWidgetKeys.detailsCancelledByRow,
                      label: l10n.kCancelledBy,
                      value: by.label(l10n),
                    ),
                  ],
                  if (cancellation.cancelledAt case final at?) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: RidesWidgetKeys.detailsCancelledAtRow,
                      label: l10n.kCancelledOn,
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
          if (ride.rider case final rider?) ...[
            AppSpacing.vGapLg,
            Text(l10n.kCustomerDetails, style: text.titleMedium),
            AppSpacing.vGapMd,
            RideRiderTile(key: RidesWidgetKeys.detailsRiderTile, rider: rider),
          ],
          AppSpacing.vGapMd,
          if (ride.vehicle case final vehicle?) ...[
            AppSectionCard(
              child: RideVehicleRow(
                key: RidesWidgetKeys.detailsVehicleRow,
                name: vehicle.name ?? AppStrings.emptyValue,
                imageUrl: vehicle.imageUrl,
                fare: fareDetails?.total ?? ride.fare.estimatedAmount,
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
          if ((status?.canCancel ?? false) &&
              !(ride.dispatch.driverStatus?.isGivenUp ?? false)) ...[
            AppSpacing.vGapLg,
            BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
              selector: (state) => state.apiStatus.isLoading,
              builder: (context, cancelling) => AppButton.destructive(
                key: RidesWidgetKeys.detailsCancelRideButton,
                label: l10n.kCancelRide,
                isLoading: cancelling,
                onPressed: () => _cancel(context),
              ),
            ),
          ],
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}
