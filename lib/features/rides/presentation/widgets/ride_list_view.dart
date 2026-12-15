import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/mixins/mixins.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_list/ride_list_cubit.dart';

/// The rides of the [C] above it (Upcoming Rides, a History tab): a skeleton
/// of [placeholder] cards on first load, then a card per ride from
/// [itemBuilder] (or [empty], centred in the space left). Scrolling to the end loads the next page,
/// pull to refresh reloads silently, and a failure is an error toast. The
/// list scrolls under the frosted nav bar (padded below).
class RideListView<C extends RideListCubit> extends StatefulWidget {
  const RideListView({
    required this.itemBuilder,
    required this.empty,
    required this.placeholder,
    required this.scrollKey,
    this.upcomingOnly = false,
    this.emptyBottomGap = AppSpacing.none,
    this.animateEntrance = true,
    super.key,
  });

  final Widget Function(BuildContext context, Ride ride) itemBuilder;

  /// Shown when the list has no rides (an `AppEmptyState`).
  final Widget empty;

  /// One card of the real card's shape, skeletonized while loading.
  final Widget placeholder;
  final Key scrollKey;

  /// Shows [RideListState.upcoming]: open requests first, no ride under way.
  final bool upcomingOnly;

  /// Extra space kept under [empty], lifting it: a page without the nav bar
  /// passes its app bar's height, else [empty] looks too low.
  final double emptyBottomGap;

  /// Cards fade in one after another. Off on a pushed page: its transition
  /// already brings the cards in, and a second one on top looks jerky.
  final bool animateEntrance;

  @override
  State<RideListView<C>> createState() => _RideListViewState<C>();
}

class _RideListViewState<C extends RideListCubit> extends State<RideListView<C>>
    with InfiniteScrollMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<C>();
    attachScrollListener(
      scrollController: _scrollController,
      isLoading: () => cubit.state.isBusy,
      canFetchMore: () => cubit.state.hasMore,
      onFetch: cubit.loadMore,
    );
  }

  @override
  void dispose() {
    detachScrollListener(_scrollController);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.placeholder.skeletonize();
    return BlocListener<C, RideListState>(
      listenWhen: (a, b) => a.errorMessage != b.errorMessage,
      listener: (_, state) {
        final message = state.errorMessage;
        if (message != null) alertService.showErrorMessage(message);
      },
      child: CustomScrollView(
        key: widget.scrollKey,
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(child: AppSpacing.vGapMd),
          BlocBuilder<C, RideListState>(
            buildWhen: (a, b) =>
                a.rides != b.rides || a.isFirstLoad != b.isFirstLoad,
            builder: (context, state) {
              final rides = widget.upcomingOnly
                  ? state.upcoming
                  : state.rides ?? const <Ride>[];
              return SkeletonSwitcher.sliver(
                loading: state.isFirstLoad,
                skeleton: _WithEndGap([_Skeleton(placeholder: placeholder)]),
                // Centred in the space above the nav bar.
                child: rides.isEmpty
                    ? SliverEmptyFill(
                        bottom: context.bottomInset + widget.emptyBottomGap,
                        child: widget.empty,
                      )
                    : _WithEndGap([
                        SliverList.separated(
                          itemCount: rides.length,
                          separatorBuilder: (_, _) => AppSpacing.vGapMd,
                          itemBuilder: (context, i) {
                            final card = widget.itemBuilder(context, rides[i]);
                            if (!widget.animateEntrance) return card;
                            return EntranceAnimation(
                              // Each page staggers from its own first card.
                              delay: AppMotion.stagger(
                                i % AppConstants.defaultPageSize,
                              ),
                              child: card,
                            );
                          },
                        ),
                        // The next page: a skeleton card while it loads.
                        SliverToBoxAdapter(
                          child: BlocSelector<C, RideListState, bool>(
                            selector: (state) => state.loadingMore,
                            builder: (_, loadingMore) => loadingMore
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [AppSpacing.vGapMd, placeholder],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ]),
              );
            },
          ),
        ],
      ).withPullToRefresh(onRefresh: () => context.read<C>().refresh()),
    );
  }
}

/// [slivers], then a gap so the last card clears the nav bar / home indicator.
class _WithEndGap extends StatelessWidget {
  const _WithEndGap(this.slivers);

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      ...slivers,
      const SliverToBoxAdapter(child: AppSpacing.vGapMd),
      SliverToBoxAdapter(child: SizedBox(height: context.bottomInset)),
    ],
  );
}

/// Placeholder cards while the first load runs.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.placeholder});

  static const int _count = 3;

  final Widget placeholder;

  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: _count,
    separatorBuilder: (_, _) => AppSpacing.vGapMd,
    itemBuilder: (_, _) => placeholder,
  );
}
