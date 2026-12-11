import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_offer/ride_offer_cubit.dart';
import 'ride_offer_dialog.dart';

/// Shows [RideOfferDialog] for each new ride offer, once per offer and one at
/// a time. Placed around the signed-in shell (`DashboardRoutes`), which stays
/// mounted under every screen; the dialog opens on the root navigator, so it
/// appears over whichever screen is open.
class RideOfferGate extends StatelessWidget {
  const RideOfferGate({required this.child, super.key});

  final Widget child;

  Future<void> _show(BuildContext context, Ride ride) async {
    final cubit = context.read<RideOfferCubit>();
    await RideOfferDialog.show(
      context,
      ride: ride,
      onAnswer: cubit.applyAnswer,
      onError: () => cubit.recheck(ride.id),
    );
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
