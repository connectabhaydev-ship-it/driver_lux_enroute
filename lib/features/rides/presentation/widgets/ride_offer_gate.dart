import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_offer/ride_offer_cubit.dart';
import 'open_upcoming_ride.dart';
import 'ride_offer_dialog.dart';

/// Shows [RideOfferDialog] for each new ride offer, once per offer and one at
/// a time; an accepted one opens Active Ride. Placed in the signed-in shell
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
    if (context.mounted && context.openAcceptedRide(accepted)) {
      // The next offer's dialog must open above Active Ride, not under it.
      await WidgetsBinding.instance.endOfFrame;
    }
    cubit.showNext();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideOfferCubit>(),
    child: BlocListener<RideOfferCubit, RideOfferState>(
      listenWhen: (a, b) => b.offer != null && a.offer?.id != b.offer?.id,
      listener: (context, state) => unawaited(_show(context, state.offer!)),
      child: child,
    ),
  );
}
