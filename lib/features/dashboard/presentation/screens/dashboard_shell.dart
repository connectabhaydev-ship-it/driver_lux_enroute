import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../earnings/presentation/bloc/stale_earnings_cubit.dart';
import '../../../history/presentation/bloc/stale_history_cubit.dart';
import '../../../rides/domain/entities/ride.dart';
import '../../../rides/presentation/bloc/ride_list/ride_list_cubit.dart';
import '../../../rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import '../../../rides/presentation/widgets/active_ride_resumer.dart';
import '../../../rides/presentation/widgets/open_upcoming_ride.dart';
import '../../../rides/presentation/widgets/ride_offer_gate.dart';
import '../widgets/on_trip_cards.dart';

/// Signed-in shell: hosts the tab pages ([navigationShell], kept alive by
/// `StatefulShellRoute.indexedStack`) above the floating [AppBottomNavBar],
/// with the rides under way floating over every tab ([OnTripCards]). Holds the
/// upcoming rides, so pushes, the resume of a ride and the card work whichever
/// tab is open.
class DashboardShell extends StatefulWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  /// Height of the floating ride card (0 = none). Tabs get it on top of the nav
  /// bar's inset, so their content scrolls clear of it.
  final _cardHeight = ValueNotifier<double>(0);

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    // Ask once the driver reaches the dashboard, after the first frame so
    // the dialogs show over it.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_requestPermissions()),
    );
    // The Settings header shows this photo: load it now, so opening the tab
    // doesn't show a placeholder while it downloads or decodes.
    unawaited(
      UiUtils.precacheNetworkImage(
        getIt<AuthUseCase>().currentDriver?.profilePic,
      ),
    );
  }

  @override
  void dispose() {
    _cardHeight.dispose();
    super.dispose();
  }

  void _onCardSize(Size size) {
    if (mounted) _cardHeight.value = size.height;
  }

  /// A ride (not an unanswered offer) left the Upcoming list.
  static bool _rideLeft(RideListState before, RideListState after) {
    final left = {for (final r in after.rides ?? const <Ride>[]) r.id};
    return (before.rides ?? const <Ride>[]).any(
      (r) => !r.isRequest && !left.contains(r.id),
    );
  }

  /// One after another so system dialogs never stack: location (shares the
  /// location publisher's open request), precise location (live tracking),
  /// then notifications (ride offers and updates; the settings dialog when
  /// they're off). Android and iOS ask the same way.
  /// Location explains itself before its prompt (`BaseLocationService`);
  /// notifications are explained here, only while their prompt can show.
  Future<void> _requestPermissions() async {
    final l10n = context.l10n;
    final location = getIt<BaseLocationService>();
    if (await location.requestPermission()) {
      await location.requestPreciseAccuracy();
    }
    final permissions = getIt<PermissionService>();
    if (await permissions.canAskNotifications()) {
      await permissions.explain(
        icon: UniversalImage(path: Assets.svgs.bell.path),
        title: l10n.kNotificationRationaleTitle,
        message: l10n.kNotificationRationaleMessage,
      );
    }
    await getIt<BaseNotificationService>().requestPermission();
  }

  void _onTap(int index) => navigationShell.goBranch(
    index,
    // Tapping the open tab again returns it to its first page.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocProvider(
      providers: [
        // At once, not when first read: pushes must reach the list even when
        // no tab shows it yet.
        BlocProvider(
          lazy: false,
          create: (_) => getIt<UpcomingRidesCubit>()..load(),
        ),
        BlocProvider(create: (_) => getIt<StaleHistoryCubit>()),
        BlocProvider(create: (_) => getIt<StaleEarningsCubit>()),
      ],
      child: BlocListener<UpcomingRidesCubit, RideListState>(
        listenWhen: _rideLeft,
        listener: (context, _) {
          context.read<StaleHistoryCubit>().rideEnded();
          context.read<StaleEarningsCubit>().rideEnded();
        },
        child: ActiveRideResumer(
          child: RideOfferGate(
            child: Builder(builder: (context) => _scaffold(context, l10n)),
          ),
        ),
      ),
    );
  }

  Widget _scaffold(BuildContext context, AppLocalizations l10n) => AppScaffold(
    key: DashboardWidgetKeys.page,
    padded: false,
    // Tabs own their top inset.
    safeTop: false,
    // Tab content scrolls under the frosted nav bar; each tab's scroll
    // view pads by `context.bottomInset`.
    safeBottom: false,
    extendBody: true,
    body: _body(),
    bottomNavigationBar: AppBottomNavBar(
      leading: UniversalImage(
        path: Assets.images.luxLogo.path,
        height: AppSizes.navLogoHeight,
      ),
      leadingLabel: l10n.kOngoingRides,
      onLeadingTap: context.openOngoingRides,
      currentIndex: navigationShell.currentIndex,
      onTap: _onTap,
      // Order matches the branches in DashboardRoutes.
      items: [
        AppNavItem(
          icon: Assets.svgs.clock,
          label: l10n.kHistory,
          id: 'history',
        ),
        AppNavItem(
          icon: Assets.svgs.earnings,
          label: l10n.kEarnings,
          id: 'earnings',
        ),
        AppNavItem(
          icon: Assets.svgs.settings,
          label: l10n.kSettings,
          id: 'settings',
        ),
      ],
    ),
  );

  /// The tabs, and the ride card just above the nav bar (the body runs under
  /// the bar, whose height is the bottom inset here).
  Widget _body() => Builder(
    builder: (context) {
      final media = MediaQuery.of(context);
      return Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder<double>(
              valueListenable: _cardHeight,
              builder: (_, height, child) => MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(
                    bottom: media.padding.bottom + height,
                  ),
                ),
                child: child!,
              ),
              child: navigationShell,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: media.padding.bottom,
            child: MeasureSize(
              onChange: _onCardSize,
              child: const OnTripCards(),
            ),
          ),
        ],
      );
    },
  );
}
