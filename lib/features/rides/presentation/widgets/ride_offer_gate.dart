import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_list/ride_list_cubit.dart';
import '../bloc/ride_offer/ride_offer_cubit.dart';
import '../bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'open_upcoming_ride.dart';
import 'ride_offer_dialog.dart';

/// Shows [RideOfferDialog] for each new ride offer (also a later dispatch
/// round of the same booking), once per offer and one at a time; an accepted
/// one opens Active Ride. Offers come from ride pushes and from each fetch of
/// the Upcoming list, so a re-offer whose push was missed still shows. Placed in the signed-in shell
/// (`DashboardShell`, under its `UpcomingRidesCubit`), which stays mounted
/// under every screen; the dialog opens on the root navigator, so it
/// appears over whichever screen is open.
class RideOfferGate extends StatelessWidget {
  const RideOfferGate({required this.child, super.key});

  final Widget child;

  Future<void> _show(BuildContext context, Ride ride) async {
    final cubit = context.read<RideOfferCubit>();
    Ride? accepted;
    await RideOfferDialog.show(
      context,
      ride: ride,
      onAnswer: (answer) {
        accepted = answer.answeredRide;
        cubit.applyAnswer(answer);
      },
      onError: () => cubit.recheck(ride.id),
    );
    // Active Ride must not cover permission dialogs still open underneath.
    if (accepted != null) await getIt<BaseDriverPermissionService>().settled;
    if (context.mounted && context.openAcceptedRide(accepted)) {
      // The next offer's dialog must open above Active Ride, not under it.
      await WidgetsBinding.instance.endOfFrame;
    }
    cubit.showNext();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideOfferCubit>(),
    child: MultiBlocListener(
      listeners: [
        BlocListener<RideOfferCubit, RideOfferState>(
          listenWhen: (a, b) =>
              b.offer != null && a.offer?.offerKey != b.offer?.offerKey,
          listener: (context, state) => unawaited(_show(context, state.offer!)),
        ),
        // A finished load or pull to refresh, not each push applied to it.
        BlocListener<UpcomingRidesCubit, RideListState>(
          listenWhen: (a, b) => b.apiStatus.isSuccess && !a.apiStatus.isSuccess,
          listener: (context, state) => context
              .read<RideOfferCubit>()
              .offerFromList(state.rides ?? const []),
        ),
      ],
      child: child,
    ),
  );
}
