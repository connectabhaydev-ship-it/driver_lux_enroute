import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../injection_container.dart';
import '../bloc/ride_list/ride_list_cubit.dart';
import '../bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'open_upcoming_ride.dart';

/// Takes the driver back to their rides under way, once per session: Active
/// Ride for the only one, or for the one on trip (its GPS trail is recorded
/// only there); several with none on trip open Ongoing Rides to pick from.
/// Checks the cached list on open and the first network
/// answer, then stops, so a later refresh never pulls the driver away. Waits
/// for the dashboard's permission dialogs: a page pushed over them hides them.
/// Placed
/// in the dashboard shell, so it works whichever tab opens first.
class ActiveRideResumer extends StatefulWidget {
  const ActiveRideResumer({required this.child, super.key});

  final Widget child;

  @override
  State<ActiveRideResumer> createState() => _ActiveRideResumerState();
}

class _ActiveRideResumerState extends State<ActiveRideResumer> {
  /// Done for this session (resumed, or the first answer had none).
  bool _done = false;

  /// The permission dialogs are answered: a ride may open.
  bool _ready = false;

  /// The first network answer came (maybe while the dialogs were open).
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    await getIt<BaseDriverPermissionService>().settled;
    if (!mounted) return;
    _ready = true;
    final state = context.read<UpcomingRidesCubit>().state;
    _resume(state);
    // Cached and not being fetched: a later pull to refresh must not resume.
    if (_answered || (!state.isFirstLoad && !state.apiStatus.isLoading)) {
      _done = true;
    }
  }

  void _resume(RideListState state) {
    if (_done || !mounted) return;
    final underway = state.underway;
    if (underway.isEmpty) return;
    _done = true;
    final ride = underway.length == 1
        ? underway.single
        : underway.where((r) => r.status == BookingStatus.onTrip).firstOrNull;
    if (ride == null) {
      context.openOngoingRides();
    } else {
      context.openUnderwayRide(ride);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<UpcomingRidesCubit, RideListState>(
        listenWhen: (a, b) =>
            !_done && a.apiStatus.isLoading && !b.apiStatus.isLoading,
        listener: (context, state) {
          _answered = true;
          if (!_ready) return;
          _resume(state);
          _done = true;
        },
        child: widget.child,
      );
}
