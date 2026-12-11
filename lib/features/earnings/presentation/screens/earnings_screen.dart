import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../rides/domain/entities/ride.dart';
import '../../domain/entities/earnings_week.dart';
import '../bloc/earnings_cubit.dart';
import '../bloc/earnings_state.dart';
import '../widgets/earnings_banner.dart';
import '../widgets/earnings_filter_sheet.dart';
import '../widgets/earnings_transaction_card.dart';
import '../widgets/earnings_week_summary.dart';

/// Earnings tab: the selected week's total, the week and filter shown, then
/// its rides (Latest Transactions on the latest week). Cached; fetched once, then on pull to refresh.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  static const String routeName = '/earnings';

  @override
  Widget build(BuildContext context) => BlocProvider(
    // The dashboard keeps this tab alive, so the cubit outlives tab switches.
    create: (_) => getIt<EarningsCubit>()..load(),
    child: BlocListener<EarningsCubit, EarningsState>(
      listenWhen: (a, b) => a.errorMessage != b.errorMessage,
      listener: (_, state) {
        final message = state.errorMessage;
        if (message != null) alertService.showErrorMessage(message);
      },
      child: const _EarningsView(),
    ),
  );
}

class _EarningsView extends StatelessWidget {
  const _EarningsView();

  String _money(num amount) => CurrencyUtils.format(amount);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: EarningsWidgetKeys.page,
      appBar: AppAppBar(
        title: l10n.kEarnings,
        centerTitle: true,
        actions: [
          // TODO(icon): filter — an icon button once the asset is provided.
          AppTextLink(
            key: EarningsWidgetKeys.filterButton,
            text: l10n.kFilter,
            onTap: () => EarningsFilterSheet.show(context),
          ),
        ],
      ),
      // The list scrolls under the frosted nav bar (end padded below).
      safeBottom: false,
      body:
          CustomScrollView(
            key: EarningsWidgetKeys.scrollView,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // No top padding: the banner artwork already rises above the card
              // and fills the gap under the title (design).
              SliverToBoxAdapter(
                child: BlocBuilder<EarningsCubit, EarningsState>(
                  buildWhen: (a, b) =>
                      a.overview?.total != b.overview?.total ||
                      a.showSkeleton != b.showSkeleton,
                  builder: (_, state) => EarningsBanner(
                    total: _money(state.overview?.total ?? 0),
                    loading: state.showSkeleton,
                  ),
                ),
              ),
              // The selected week and filter, so the driver knows what the
              // total and the list are for; hidden without weeks.
              SliverToBoxAdapter(
                child:
                    BlocSelector<
                      EarningsCubit,
                      EarningsState,
                      (EarningsWeek?, EarningsFilter)
                    >(
                      selector: (state) =>
                          (state.overview?.selected, state.filter),
                      builder: (context, selection) {
                        final (week, filter) = selection;
                        if (week == null) return const SizedBox.shrink();
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSpacing.vGapMd,
                            EarningsWeekSummary(
                              key: EarningsWidgetKeys.weekSummary,
                              week: week,
                              filter: filter,
                              onTap: () => EarningsFilterSheet.show(context),
                            ),
                          ],
                        );
                      },
                    ),
              ),
              // "Latest Transactions" only on the latest week, and only with
              // rides; otherwise just the gap.
              SliverToBoxAdapter(
                child: BlocSelector<EarningsCubit, EarningsState, bool>(
                  selector: (state) {
                    final overview = state.overview;
                    return overview?.latestWeek != null &&
                        overview!.isOnLatestWeek &&
                        (overview.shown?.rides.isNotEmpty ?? false);
                  },
                  builder: (_, show) => show
                      ? Text(
                          l10n.kLatestTransactions,
                          key: EarningsWidgetKeys.latestTransactionsTitle,
                          style: context.text.labelLarge,
                        ).withPadding(AppSpacing.vSmd)
                      : AppSpacing.vGapMd,
                ),
              ),
              BlocBuilder<EarningsCubit, EarningsState>(
                buildWhen: (a, b) =>
                    a.overview?.shown != b.overview?.shown ||
                    a.showSkeleton != b.showSkeleton,
                builder: (_, state) {
                  final rides = state.overview?.shown?.rides ?? const [];
                  return SkeletonSwitcher.sliver(
                    loading: state.showSkeleton,
                    skeleton: const _WithBottomInset(_Skeleton()),
                    // Empty: centred in the space left above the nav bar.
                    child: rides.isEmpty
                        ? SliverEmptyFill(
                            bottom: context.bottomInset,
                            child: AppEmptyState(
                              key: EarningsWidgetKeys.emptyState,
                              physics: const NeverScrollableScrollPhysics(),
                              image: UniversalImage(
                                path: Assets.images.noHistory.path,
                              ),
                              title: l10n.kNoTransactions,
                              message: l10n.kNoTransactionsMessage,
                            ),
                          )
                        : _WithBottomInset(
                            SliverPadding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              sliver: SliverList.separated(
                                itemCount: rides.length,
                                separatorBuilder: (_, _) => AppSpacing.vGapMd,
                                itemBuilder: (_, i) => EntranceAnimation(
                                  delay: AppMotion.stagger(i),
                                  child: _card(rides[i]),
                                ),
                              ),
                            ),
                          ),
                  );
                },
              ),
            ],
          ).withPullToRefresh(
            onRefresh: () => context.read<EarningsCubit>().refresh(),
          ),
    );
  }

  Widget _card(Ride ride) => EarningsTransactionCard(
    key: EarningsWidgetKeys.transactionCard(ride.id),
    amountKey: EarningsWidgetKeys.transactionAmountText(ride.id),
    pickup: ride.pickup ?? AppStrings.emptyValue,
    dropOff: ride.dropOff,
    at: ride.shownAt,
    amount: _money(ride.driverAmount ?? 0),
    status: ride.driverPaymentStatus,
  );
}

/// [sliver], then a gap so the last card clears the nav bar / home
/// indicator (not after the empty state, which reserves it itself).
class _WithBottomInset extends StatelessWidget {
  const _WithBottomInset(this.sliver);

  final Widget sliver;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      sliver,
      SliverToBoxAdapter(child: SizedBox(height: context.bottomInset)),
    ],
  );
}

/// Cards of the same shape while the first load runs.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  static const int _count = 3;

  @override
  Widget build(BuildContext context) {
    final amount = CurrencyUtils.format(0);
    return SliverList.separated(
      itemCount: _count,
      separatorBuilder: (_, _) => AppSpacing.vGapMd,
      itemBuilder: (_, _) => EarningsTransactionCard(
        pickup: AppStrings.emptyValue,
        dropOff: AppStrings.emptyValue,
        at: DateTime.fromMillisecondsSinceEpoch(0),
        amount: amount,
        status: DriverPayoutStatus.pending,
      ).skeletonize(),
    );
  }
}
