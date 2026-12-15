import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../bloc/upcoming_rides/upcoming_rides_cubit.dart';
import '../screens/active_ride_screen.dart';
import '../screens/ride_details_screen.dart';
import 'cancel_ride_dialog.dart';
import 'open_upcoming_ride.dart';
import 'ride_assignment_listener.dart';
import 'ride_list_view.dart';
import 'ride_request_card.dart';
import 'upcoming_ride_card.dart';

/// History's Upcoming list: the driver's open ride requests (dispatch offers)
/// on top, then their rides not started yet, each by pickup time (a ride under
/// way is on Ongoing Rides). A request has
/// Reject / Accept (which opens Active Ride) and opens Ride Details (offer mode); a ride opens Active Ride or Ride
/// Details. Reads the dashboard's [UpcomingRidesCubit].
class UpcomingRidesList extends StatelessWidget {
  const UpcomingRidesList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rides = context.read<UpcomingRidesCubit>();
    return BlocProvider(
      create: (_) => getIt<RideAssignmentCubit>(),
      child: RideAssignmentListener(
        onSuccess: (answer) {
          rides.applyAnswer(answer);
          context.openAcceptedRide(answer.answeredRide);
        },
        // The offer may have expired or been taken by another driver.
        onError: rides.refresh,
        child: RideListView<UpcomingRidesCubit>(
          scrollKey: RidesWidgetKeys.scrollView,
          upcomingOnly: true,
          empty: AppEmptyState(
            key: RidesWidgetKeys.emptyState,
            physics: const NeverScrollableScrollPhysics(),
            image: UniversalImage(path: Assets.images.noHistory.path),
            title: TripHistoryTab.upcoming.emptyTitle(l10n),
            message: TripHistoryTab.upcoming.emptyMessage(l10n),
          ),
          placeholder: RideSummaryCard(
            pickup: AppStrings.emptyValue,
            dropOff: AppStrings.emptyValue,
            at: DateTime.fromMillisecondsSinceEpoch(0),
          ),
          itemBuilder: (_, ride) =>
              ride.isRequest ? _RequestItem(ride: ride) : _RideItem(ride: ride),
        ),
      ),
    );
  }
}

/// An accepted ride: the card opens Active Ride while the ride can still
/// move on, the link opens Ride Details.
class _RideItem extends StatelessWidget {
  const _RideItem({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) => UpcomingRideCard(
    key: RidesWidgetKeys.rideCard(ride.id),
    ride: ride,
    onViewDetails: () =>
        context.openUpcomingRide(RideDetailsScreen.routeName, ride),
    onTap: ride.canGoToRide
        ? () => context.openUpcomingRide(ActiveRideScreen.routeName, ride)
        : null,
  );
}

/// An open ride request: Reject (after a confirm) / Accept in place, or the
/// card opens Ride Details (offer mode). It leaves the list when the offer runs out. Only this card rebuilds while its answer is sent.
class _RequestItem extends StatelessWidget {
  const _RequestItem({required this.ride});

  final Ride ride;

  Future<void> _reject(BuildContext context) async {
    final cubit = context.read<RideAssignmentCubit>();
    if (!await confirmRejectRide(context)) return;
    await cubit.reject(ride);
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<RideAssignmentCubit, RideAssignmentState, DriverStatus?>(
        selector: (state) => state.sendingFor(ride.id),
        builder: (context, sending) => RideRequestCard(
          key: RidesWidgetKeys.rideCard(ride.id),
          ride: ride,
          sending: sending,
          onTap: () =>
              context.openUpcomingRide(RideDetailsScreen.routeName, ride),
          onAccept: () => context.read<RideAssignmentCubit>().accept(ride),
          onReject: () => _reject(context),
          onExpired: () => context.read<UpcomingRidesCubit>().remove(ride.id),
        ),
      );
}
