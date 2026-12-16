import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_update.dart';
import '../args/ride_args.dart';
import '../bloc/ongoing_rides/ongoing_rides_cubit.dart';
import '../bloc/ride_list/ride_list_cubit.dart';
import '../bloc/upcoming_rides/upcoming_rides_cubit.dart';
import '../widgets/ride_list_view.dart';
import '../widgets/upcoming_ride_card.dart';
import 'active_ride_screen.dart';
import 'ride_details_screen.dart';

/// Only the rides under way (on the way, arrived, on trip), opened from the
/// LUX logo in the bottom nav. A card opens Active Ride, its link Ride
/// Details. Needs the dashboard's [UpcomingRidesCubit] above it (the route
/// provides it): steps and cancels reach both lists.
class OngoingRidesScreen extends StatelessWidget {
  const OngoingRidesScreen({super.key});

  static const String path = 'ongoing';
  static const String routeName = '${RoutePaths.history}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => getIt<OngoingRidesCubit>()
      ..showKnown(context.read<UpcomingRidesCubit>().state)
      ..load(),
    child: BlocListener<UpcomingRidesCubit, RideListState>(
      listenWhen: (a, b) => !listEquals(a.underway, b.underway),
      listener: _addStarted,
      child: const _OngoingRidesView(),
    ),
  );

  /// A ride started from elsewhere while this page is open (an offer accepted
  /// in the dialog) joins the list.
  void _addStarted(BuildContext context, RideListState upcoming) {
    final ongoing = context.read<OngoingRidesCubit>();
    final shown = {for (final r in ongoing.state.rides ?? <Ride>[]) r.id};
    for (final ride in upcoming.underway) {
      if (!shown.contains(ride.id)) ongoing.applyUpdate(RideChanged(ride));
    }
  }
}

class _OngoingRidesView extends StatelessWidget {
  const _OngoingRidesView();

  void _open(BuildContext context, String routeName, Ride ride) => context.push(
    routeName,
    extra: RideArgs.fromList(
      ride,
      context.read<UpcomingRidesCubit>(),
      alsoIn: context.read<OngoingRidesCubit>(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: RidesWidgetKeys.ongoingPage,
      appBar: AppAppBar(title: l10n.kOngoingRides),
      // The list scrolls behind the gesture bar (end padded by the list).
      safeBottom: false,
      // The list has its own top and bottom gaps: sides only.
      padded: false,
      body: RideListView<OngoingRidesCubit>(
        scrollKey: RidesWidgetKeys.ongoingScrollView,
        emptyBottomGap: AppSizes.appBarHeight,
        animateEntrance: false,
        empty: AppEmptyState(
          key: RidesWidgetKeys.ongoingEmptyState,
          physics: const NeverScrollableScrollPhysics(),
          animateEntrance: false,
          image: UniversalImage(path: Assets.images.noHistory.path),
          title: l10n.kNoOngoingRides,
          message: l10n.kNoOngoingRidesMessage,
        ),
        placeholder: UpcomingRideCard(
          ride: Ride(
            id: AppStrings.emptyValue,
            pickup: AppStrings.emptyValue,
            dropOff: AppStrings.emptyValue,
            scheduledAt: DateTime.fromMillisecondsSinceEpoch(0),
            status: BookingStatus.enRoute,
          ),
        ),
        itemBuilder: (context, ride) => UpcomingRideCard(
          key: RidesWidgetKeys.ongoingRideCard(ride.id),
          ride: ride,
          onTap: () => _open(context, ActiveRideScreen.routeName, ride),
          onViewDetails: () =>
              _open(context, RideDetailsScreen.routeName, ride),
        ),
      ).withPadding(AppSpacing.screen),
    );
  }
}
