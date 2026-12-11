import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_watch/ride_watch_cubit.dart';

/// Keeps an open ride screen in step with pushes about [ride]:
/// - a change rebuilds [builder] with the new ride and calls [onChanged];
/// - a cancel or reassign toasts why and returns to Upcoming Rides (the
///   list has already dropped the ride).
class RideWatch extends StatelessWidget {
  const RideWatch({
    required this.ride,
    required this.builder,
    this.onChanged,
    super.key,
  });

  final Ride ride;
  final Widget Function(BuildContext context, Ride ride) builder;
  final ValueChanged<Ride>? onChanged;

  /// Toasts why the ride is gone (unless [silent]) and returns to Upcoming
  /// Rides.
  static void leave(
    BuildContext context,
    RideRemovalReason reason, {
    bool silent = false,
  }) {
    if (!silent) alertService.showAlert(reason.message(context.l10n));
    context.go(RoutePaths.upcomingRides);
  }

  void _onUpdate(BuildContext context, RideWatchState state) {
    if (state.removed case final reason?) {
      leave(context, reason);
      return;
    }
    onChanged?.call(state.ride);
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideWatchCubit>(param1: ride),
    child: BlocConsumer<RideWatchCubit, RideWatchState>(
      listener: _onUpdate,
      buildWhen: (a, b) => a.ride != b.ride,
      builder: (context, state) => builder(context, state.ride),
    ),
  );
}
