import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_update.dart';
import '../bloc/ride_watch/ride_watch_cubit.dart';

/// The toast when a ride on screen goes away: the server's text, else the
/// reason's own.
extension RideRemovedNotice on RideRemoved {
  String notice(AppLocalizations l10n) => message ?? reason.message(l10n);
}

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
    RideRemoved removed, {
    bool silent = false,
  }) {
    if (!silent) alertService.showAlert(removed.notice(context.l10n));
    context.go(RoutePaths.upcomingRides);
  }

  void _onUpdate(BuildContext context, RideWatchState state) {
    if (state.removed case final removed?) {
      leave(context, removed);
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
