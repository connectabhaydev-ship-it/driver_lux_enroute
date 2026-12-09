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
import '../../../rides/domain/entities/ride.dart';
import '../../../rides/domain/entities/ride_fare.dart';
import '../../../rides/presentation/args/ride_args.dart';
import '../../../rides/presentation/screens/ride_details_screen.dart';
import '../../../rides/presentation/widgets/ride_list_view.dart';
import '../bloc/history_rides_cubit.dart';
import '../widgets/history_ride_card.dart';

/// History tab of the dashboard: Ongoing / Completed / Cancelled switch and
/// the driver's rides on the selected tab. Each tab has its own cached cubit,
/// is fetched the first time it's opened and then kept alive, so switching
/// back never refetches (pull to refresh reloads it silently).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  static const String routeName = '/history';

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Visual-only: nothing else reads the selected tab.
  final _tab = ValueNotifier(TripHistoryTab.ongoing);

  /// Tabs opened so far; only these are built (and fetched).
  final _opened = <TripHistoryTab>{};

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: HistoryWidgetKeys.page,
      appBar: AppAppBar(title: l10n.kHistory, centerTitle: true),
      // The list scrolls under the frosted nav bar (end padded below).
      safeBottom: false,
      body: ValueListenableBuilder<TripHistoryTab>(
        valueListenable: _tab,
        builder: (context, tab, _) {
          _opened.add(tab);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSegmentedControl<TripHistoryTab>(
                key: HistoryWidgetKeys.tabsSegmented,
                selected: tab,
                onChanged: (value) => _tab.value = value,
                segments: [
                  for (final t in TripHistoryTab.values)
                    AppSegment(value: t, label: t.label(l10n), id: t.name),
                ],
              ),
              Expanded(
                child: IndexedStack(
                  index: tab.index,
                  children: [
                    for (final t in TripHistoryTab.values)
                      _opened.contains(t)
                          ? _HistoryTabList(tab: t)
                          : const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One tab's rides, with its own cubit (it lives as long as the tab).
class _HistoryTabList extends StatelessWidget {
  const _HistoryTabList({required this.tab});

  final TripHistoryTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Design: Ongoing cards show no status line.
    final showStatus = tab != TripHistoryTab.ongoing;
    return BlocProvider(
      create: (_) => getIt<HistoryRidesCubit>(param1: tab)..load(),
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
          showStatus: showStatus,
          ride: Ride(
            id: AppStrings.emptyValue,
            pickup: AppStrings.emptyValue,
            dropOff: AppStrings.emptyValue,
            scheduledAt: DateTime.fromMillisecondsSinceEpoch(0),
            status: tab.status,
            fare: const RideFare(estimatedAmount: 0),
          ),
        ),
        // Same Ride Details as Upcoming Rides; a cancel or status step
        // from there updates this tab without a refetch.
        itemBuilder: (context, ride) => HistoryRideCard(
          key: HistoryWidgetKeys.rideCard(ride.id),
          ride: ride,
          showStatus: showStatus,
          onTap: () => context.push(
            RideDetailsScreen.routeName,
            extra: RideArgs.fromList(ride, context.read<HistoryRidesCubit>()),
          ),
        ),
      ),
    );
  }
}
