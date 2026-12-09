import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_list_view.dart';
import '../widgets/ride_request_card.dart';
import '../widgets/upcoming_ride_card.dart';
import 'ride_details_screen.dart';
import 'ride_request_screen.dart';

/// Upcoming Rides tab: one list, sorted by pickup time, of the driver's
/// upcoming and active rides and their open ride requests (dispatch offers).
/// A request has Reject / Accept and opens Ride Request; a ride opens Ride
/// Details. Cached; fetched once, then on pull to refresh.
class UpcomingRidesScreen extends StatelessWidget {
  const UpcomingRidesScreen({super.key});

  static const String routeName = '/upcoming-rides';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      // The dashboard keeps this tab alive, so the cubit outlives tab switches.
      BlocProvider(create: (_) => getIt<UpcomingRidesCubit>()..load()),
      BlocProvider(create: (_) => getIt<RideAssignmentCubit>()),
    ],
    child: const _UpcomingRidesView(),
  );
}

class _UpcomingRidesView extends StatelessWidget {
  const _UpcomingRidesView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rides = context.read<UpcomingRidesCubit>();
    return RideAssignmentListener(
      onSuccess: rides.applyAnswer,
      // The offer may have expired or been taken by another driver.
      onError: rides.refresh,
      child: AppScaffold(
        key: RidesWidgetKeys.page,
        appBar: AppAppBar(title: l10n.kUpcomingRides, centerTitle: true),
        // The list scrolls under the frosted nav bar (end padded below).
        safeBottom: false,
        body: RideListView<UpcomingRidesCubit>(
          scrollKey: RidesWidgetKeys.scrollView,
          empty: AppEmptyState(
            key: RidesWidgetKeys.emptyState,
            physics: const NeverScrollableScrollPhysics(),
            image: UniversalImage(path: Assets.images.noHistory.path),
            title: l10n.kNoUpcomingRides,
            message: l10n.kNoUpcomingRidesMessage,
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

/// Opens [routeName] for [ride] and applies the answer it pops with (an
/// accepted, rejected or cancelled ride), without a refetch.
Future<void> _open(BuildContext context, String routeName, Ride ride) async {
  final rides = context.read<UpcomingRidesCubit>();
  final answer = await context.push<RideAssignmentState>(
    routeName,
    extra: ride,
  );
  if (answer != null) rides.applyAnswer(answer);
}

/// An accepted ride; the card opens Ride Details.
class _RideItem extends StatelessWidget {
  const _RideItem({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) => UpcomingRideCard(
    key: RidesWidgetKeys.rideCard(ride.id),
    ride: ride,
    onViewDetails: () => _open(context, RideDetailsScreen.routeName, ride),
  );
}

/// An open ride request: Reject (after a confirm) / Accept in place, or the
/// card opens Ride Request. Only this card rebuilds while its answer is sent.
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
          onTap: () => _open(context, RideRequestScreen.routeName, ride),
          onAccept: () => context.read<RideAssignmentCubit>().accept(ride),
          onReject: () => _reject(context),
        ),
      );
}
