import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/history_rides_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/stale_history_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/screens/history_screen.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  late StaleHistoryCubit stale;

  setUp(() async {
    await setUpAuthScreens();
    stale = StaleHistoryCubit();
  });
  tearDown(getIt.reset);

  void useRepository(FakeRidesRepository repo) => getIt
    ..unregister<HistoryRidesCubit>()
    ..registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
      (tab, _) => HistoryRidesCubit(tab: tab, ridesUseCase: RidesUseCase(repo)),
    );

  /// History under the dashboard's cubits, on the tab its URL names.
  Future<GoRouter> pumpHistory(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: RoutePaths.history,
      routes: [
        GoRoute(
          path: RoutePaths.history,
          builder: (_, state) =>
              HistoryScreen(tab: HistoryScreen.tabOf(state.uri)),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<UpcomingRidesCubit>()..load()),
          BlocProvider.value(value: stale),
        ],
        child: MaterialApp.router(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> openTab(WidgetTester tester, TripHistoryTab tab) async {
    await tester.tap(find.byKey(CommonWidgetKeys.segment(tab.name)));
    await tester.pumpAndSettle();
  }

  const id = 'b1';
  final ride = Ride(
    id: id,
    pickup: 'Pickup',
    dropOff: 'Drop-off',
    scheduledAt: DateTime(2024, 5, 28, 17, 30),
    status: BookingStatus.completed,
    fare: const RideFare(estimatedAmount: 80),
  );

  testWidgets('HistoryWidgetKeys are wired', (tester) async {
    final repo = FakeRidesRepository(rides: [ride]);
    useRepository(repo);
    await pumpHistory(tester);
    for (final key in [
      HistoryWidgetKeys.page,
      HistoryWidgetKeys.tabsSegmented,
      // Upcoming first: the driver's rides and offers.
      RidesWidgetKeys.emptyState,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    await openTab(tester, TripHistoryTab.completed);
    for (final key in [
      HistoryWidgetKeys.scrollView(TripHistoryTab.completed.name),
      HistoryWidgetKeys.rideCard(id),
      HistoryWidgetKeys.amountText(id),
      HistoryWidgetKeys.statusLabel(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(repo.calls, ['list:completed:0']);
    // Same top gap as Earnings' banner.
    expect(
      tester.getRect(find.byKey(HistoryWidgetKeys.tabsSegmented)).top -
          tester.getRect(find.byType(AppBar)).bottom,
      AppSpacing.md,
    );
    // No band under the list: it scrolls right down to the bottom.
    final list = HistoryWidgetKeys.scrollView(TripHistoryTab.completed.name);
    expect(
      tester.getRect(find.byKey(list)).bottom,
      tester.getRect(find.byKey(HistoryWidgetKeys.page)).bottom,
    );

    // Away and back: kept alive, no refetch.
    await openTab(tester, TripHistoryTab.upcoming);
    await openTab(tester, TripHistoryTab.completed);
    expect(repo.calls, ['list:completed:0']);
  });

  testWidgets('an empty tab shows its empty state', (tester) async {
    useRepository(FakeRidesRepository());
    await pumpHistory(tester);
    await openTab(tester, TripHistoryTab.cancelled);
    expect(
      find.byKey(HistoryWidgetKeys.emptyState(TripHistoryTab.cancelled.name)),
      findsOneWidget,
    );
  });

  testWidgets('a link switches the tab; an unknown one shows Upcoming', (
    tester,
  ) async {
    useRepository(FakeRidesRepository());
    final router = await pumpHistory(tester);
    await openTab(tester, TripHistoryTab.completed);
    expect(find.byKey(RidesWidgetKeys.emptyState), findsNothing);

    // A tapped ride push, twice: also right after the tab was changed by hand.
    for (var i = 0; i < 2; i++) {
      router.go(RoutePaths.upcomingRides);
      await tester.pumpAndSettle();
      expect(find.byKey(RidesWidgetKeys.emptyState), findsOneWidget);
      await openTab(tester, TripHistoryTab.completed);
    }

    router.go('${RoutePaths.history}?${RoutePaths.historyTabQuery}=nope');
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.emptyState), findsOneWidget);
  });

  testWidgets('a tab reloads once when it shows after a ride ended', (
    tester,
  ) async {
    final repo = FakeRidesRepository(rides: [ride]);
    useRepository(repo);
    await pumpHistory(tester);
    await openTab(tester, TripHistoryTab.completed);
    await openTab(tester, TripHistoryTab.upcoming);
    repo.calls.clear();

    stale.rideEnded();
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty, reason: 'not on screen yet');

    await openTab(tester, TripHistoryTab.completed);
    expect(repo.calls, ['list:completed:0']);
    expect(stale.state, {TripHistoryTab.cancelled});

    // On screen when the ride ends: at once.
    stale.rideEnded();
    await tester.pumpAndSettle();
    expect(repo.calls, ['list:completed:0', 'list:completed:0']);
  });

  testWidgets('a failed reload stays due and does not loop', (tester) async {
    final repo = FakeRidesRepository(error: Exception('offline'));
    useRepository(repo);
    stale.rideEnded();
    await pumpHistory(tester);
    await openTab(tester, TripHistoryTab.completed);
    expect(repo.calls, ['list:completed:0']);
    expect(stale.state, contains(TripHistoryTab.completed));
    await openTab(tester, TripHistoryTab.upcoming);
    await openTab(tester, TripHistoryTab.completed);
    expect(repo.calls, ['list:completed:0', 'list:completed:0']);
  });

  test('the tabs due a reload survive a restart', () {
    stale.rideEnded();
    expect(StaleHistoryCubit().state, {
      TripHistoryTab.completed,
      TripHistoryTab.cancelled,
    });
  });
}
