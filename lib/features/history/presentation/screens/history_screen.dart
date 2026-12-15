import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../rides/domain/entities/ride.dart';
import '../../../rides/domain/entities/ride_fare.dart';
import '../../../rides/presentation/args/ride_args.dart';
import '../../../rides/presentation/screens/ride_details_screen.dart';
import '../../../rides/presentation/widgets/ride_list_view.dart';
import '../../../rides/presentation/widgets/upcoming_rides_list.dart';
import '../bloc/history_rides_cubit.dart';
import '../bloc/stale_history_cubit.dart';
import '../widgets/history_ride_card.dart';

/// History tab of the dashboard: Upcoming / Completed / Cancelled switch and
/// the driver's rides on the selected [tab]. The tab comes from the URL
/// (`RoutePaths.historyTab`), so a link (a tapped push, the end of a ride)
/// always opens the right one. Each tab has its own cached cubit, is fetched
/// the first time it's opened and then kept alive, so switching back never
/// refetches (pull to refresh reloads it silently), unless a ride ended since
/// ([StaleHistoryCubit]).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({this.tab = TripHistoryTab.upcoming, super.key});

  static const String routeName = RoutePaths.history;

  /// The tab [uri] asks for; Upcoming when it names none.
  static TripHistoryTab tabOf(Uri uri) =>
      TripHistoryTab.tryParse(
        uri.queryParameters[RoutePaths.historyTabQuery],
      ) ??
      TripHistoryTab.upcoming;

  final TripHistoryTab tab;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  /// Tabs opened so far; only these are built (and fetched).
  final _opened = <TripHistoryTab>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _opened.add(widget.tab);
    return AppScaffold(
      key: HistoryWidgetKeys.page,
      appBar: AppAppBar(title: l10n.kHistory, centerTitle: true),
      // The list scrolls under the frosted nav bar (end padded below).
      safeBottom: false,
      // No bottom gap here: the list has its own.
      padded: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedControl<TripHistoryTab>(
            key: HistoryWidgetKeys.tabsSegmented,
            selected: widget.tab,
            onChanged: (tab) => context.go(RoutePaths.historyTab(tab)),
            segments: [
              for (final t in TripHistoryTab.values)
                AppSegment(value: t, label: t.label(l10n), id: t.name),
            ],
          ),
          Expanded(
            child: IndexedStack(
              index: widget.tab.index,
              children: [
                for (final t in TripHistoryTab.values)
                  if (!_opened.contains(t))
                    const SizedBox.shrink()
                  else if (t == TripHistoryTab.upcoming)
                    const UpcomingRidesList()
                  else
                    _EndedRidesTab(tab: t, selected: t == widget.tab),
              ],
            ),
          ),
        ],
      ).withPadding(AppSpacing.screenWithTop),
    );
  }
}

/// The Completed or Cancelled tab, with its own cubit (it lives as long as
/// the tab). Reloads silently when it shows after a ride ended.
class _EndedRidesTab extends StatefulWidget {
  const _EndedRidesTab({required this.tab, required this.selected});

  final TripHistoryTab tab;
  final bool selected;

  @override
  State<_EndedRidesTab> createState() => _EndedRidesTabState();
}

class _EndedRidesTabState extends State<_EndedRidesTab> {
  late final HistoryRidesCubit _rides = getIt<HistoryRidesCubit>(
    param1: widget.tab,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(_EndedRidesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_rides.close());
    super.dispose();
  }

  /// The cached list, or a reload when there is none or a ride ended since.
  /// A failed reload stays due for the next time the tab shows.
  Future<void> _load() async {
    final stale = context.read<StaleHistoryCubit>();
    if (!stale.state.contains(widget.tab)) return _rides.load();
    await _rides.refresh();
    if (!stale.isClosed && _rides.state.apiStatus.isSuccess) {
      stale.reloaded(widget.tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tab = widget.tab;
    return BlocListener<StaleHistoryCubit, Set<TripHistoryTab>>(
      listenWhen: (a, b) =>
          widget.selected && !a.contains(tab) && b.contains(tab),
      listener: (_, _) => unawaited(_load()),
      child: BlocProvider.value(
        value: _rides,
        child: RideListView<HistoryRidesCubit>(
          scrollKey: HistoryWidgetKeys.scrollView(tab.name),
          empty: AppEmptyState(
            key: HistoryWidgetKeys.emptyState(tab.name),
            physics: const NeverScrollableScrollPhysics(),
            image: UniversalImage(path: Assets.images.noHistory.path),
            title: tab.emptyTitle(l10n),
            message: tab.emptyMessage(l10n),
          ),
          placeholder: HistoryRideCard(
            ride: Ride(
              id: AppStrings.emptyValue,
              pickup: AppStrings.emptyValue,
              dropOff: AppStrings.emptyValue,
              scheduledAt: DateTime.fromMillisecondsSinceEpoch(0),
              status: tab.status,
              fare: const RideFare(estimatedAmount: 0),
            ),
          ),
          itemBuilder: (context, ride) => HistoryRideCard(
            key: HistoryWidgetKeys.rideCard(ride.id),
            ride: ride,
            onTap: () => context.push(
              RideDetailsScreen.routeName,
              extra: RideArgs.fromList(ride, _rides),
            ),
          ),
        ),
      ),
    );
  }
}
