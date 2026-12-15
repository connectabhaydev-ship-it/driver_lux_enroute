import 'dart:async';

import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/dashboard/presentation/dashboard_routes.dart';
import 'package:driver_lux_enroute/features/dashboard/presentation/widgets/on_trip_cards.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week_details.dart';
import 'package:driver_lux_enroute/features/earnings/domain/use_cases/earnings_use_case.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/earnings_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/stale_earnings_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/history_rides_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/stale_history_cubit.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/args/ride_args.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ongoing_rides_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/active_ride_resumer.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_driver_permission_service.dart';
import '../../../support/fake_earnings_repository.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_notification_service.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  late FakeRideUpdatesRepository updates;

  // One for all tests: the dashboard's static routes keep its navigator key.
  final navigation = NavigationService();

  void useRides(List<Ride> rides) {
    if (getIt.isRegistered<UpcomingRidesCubit>()) {
      getIt.unregister<UpcomingRidesCubit>();
    }
    getIt.registerFactory(
      () => UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(FakeRidesRepository(rides: rides)),
        rideUpdates: fakeRideUpdates(updates),
      ),
    );
  }

  setUp(() async {
    await setUpAuthScreens();
    updates = FakeRideUpdatesRepository();
    // Settings sub-routes open on the app's root navigator.
    getIt
      ..registerSingleton<BaseNavigationService>(navigation)
      ..registerLazySingleton<BaseLocationService>(FakeLocationService.new)
      ..registerLazySingleton<BaseNotificationService>(
        FakeNotificationService.new,
      );
  });
  tearDown(getIt.reset);

  Ride underway(String id, {BookingType type = BookingType.pointToPoint}) =>
      Ride(
        id: id,
        type: type,
        status: BookingStatus.enRoute,
        pickup: 'Pickup $id',
        dropOff: 'Drop-off $id',
        fare: const RideFare(bookedHours: 3),
        dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
      );

  Widget app(RouterConfig<Object> router) => MaterialApp.router(
    theme: AppLightTheme.theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );

  GoRouter dashboard() => GoRouter(
    navigatorKey: navigationService.navigatorStateKey,
    initialLocation: RoutePaths.history,
    routes: [DashboardRoutes.shell],
  );

  testWidgets('DashboardWidgetKeys are wired; tabs switch and stay alive', (
    tester,
  ) async {
    await tester.pumpWidget(app(dashboard()));
    await tester.pumpAndSettle();
    expect(find.byKey(DashboardWidgetKeys.page), findsOneWidget);
    expect(find.byKey(HistoryWidgetKeys.page), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.emptyState), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.bottomNavTab('rides')), findsNothing);

    // The History tab chosen survives a switch of the nav tabs.
    await tester.tap(find.byKey(CommonWidgetKeys.segment('completed')));
    await tester.pumpAndSettle();
    final tabs = {
      'earnings': EarningsWidgetKeys.page,
      'settings': SettingsWidgetKeys.page,
      'history': HistoryWidgetKeys.emptyState('completed'),
    };
    for (final MapEntry(key: id, value: page) in tabs.entries) {
      await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab(id)));
      await tester.pumpAndSettle();
      expect(find.byKey(page), findsOneWidget);
    }
  });

  testWidgets('the LUX logo pushes Ongoing Rides over the dashboard; back '
      'returns to the same tab', (tester) async {
    await tester.pumpWidget(app(dashboard()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab('earnings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.bottomNavLogoButton));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.ongoingPage), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.ongoingEmptyState), findsOneWidget);
    expect(find.byKey(DashboardWidgetKeys.page), findsNothing);

    await tester.tap(find.byKey(CommonWidgetKeys.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.page), findsOneWidget);
  });

  testWidgets('the ride card floats above the nav bar on every tab, pads the '
      'tabs, and leaves with the ride', (tester) async {
    useRides(const []);
    await tester.pumpWidget(app(dashboard()));
    await tester.pumpAndSettle();
    double inset() => MediaQuery.paddingOf(
      tester.element(find.byKey(RidesWidgetKeys.emptyState)),
    ).bottom;
    final bare = inset();
    final card = find.byKey(DashboardWidgetKeys.onTripCard('a'));
    expect(card, findsNothing);

    final context = tester.element(find.byType(OnTripCards));
    final rides = context.read<UpcomingRidesCubit>();
    rides.emit(rides.state.copyWith(rides: [underway('a')]));
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
    final nav = find.byKey(CommonWidgetKeys.bottomNavTab('earnings'));
    expect(tester.getBottomLeft(card).dy, lessThan(tester.getTopLeft(nav).dy));
    final padded = MediaQuery.paddingOf(
      tester.element(find.byKey(RidesWidgetKeys.scrollView)),
    ).bottom;
    expect(padded, greaterThanOrEqualTo(bare + tester.getSize(card).height));

    final staleEarnings = context.read<StaleEarningsCubit>();
    expect(staleEarnings.state, isTrue);
    for (final id in ['earnings', 'settings']) {
      await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab(id)));
      await tester.pumpAndSettle();
      expect(card, findsOneWidget, reason: id);
    }
    expect(staleEarnings.state, isFalse);

    // Ended: no card, and the other History tabs are due a reload.
    updates.add(RideChanged(underway('a').withStatus(BookingStatus.completed)));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(rides.state.rides, isEmpty);
    expect(
      context.read<StaleHistoryCubit>().state,
      contains(TripHistoryTab.completed),
    );
    // Earnings too, reloaded once its tab shows again.
    expect(staleEarnings.state, isTrue);
    await tester.tap(nav);
    await tester.pumpAndSettle();
    expect(staleEarnings.state, isFalse);
  });

  for (final count in [0, 1, 2]) {
    testWidgets('the last item of every tab scrolls clear of the nav bar and '
        'the ride card ($count under way)', (tester) async {
      const listed = 8;
      const last = 'r${listed - 1}';
      final ended = [
        for (var i = 0; i < listed; i++)
          Ride(
            id: 'r$i',
            status: BookingStatus.completed,
            pickup: 'Pickup',
            dropOff: 'Drop-off',
          ),
      ];
      useRides([
        for (var i = 0; i < listed; i++)
          Ride(
            id: 'r$i',
            status: BookingStatus.scheduled,
            pickup: 'Pickup',
            dropOff: 'Drop-off',
            dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
          ),
      ]);
      await getIt.unregister<HistoryRidesCubit>();
      await getIt.unregister<EarningsCubit>();
      getIt
        ..registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
          (tab, _) => HistoryRidesCubit(
            tab: tab,
            ridesUseCase: RidesUseCase(FakeRidesRepository(rides: ended)),
          ),
        )
        ..registerFactory(
          () => EarningsCubit(
            earningsUseCase: EarningsUseCase(
              FakeEarningsRepository(
                weeks: const [EarningsWeek(weekString: 'w1')],
                details: {
                  'w1': EarningsWeekDetails(weekString: 'w1', rides: ended),
                },
              ),
            ),
          ),
        );
      await tester.pumpWidget(app(dashboard()));
      await tester.pumpAndSettle();
      // Added after the launch, which would resume a ride (Active Ride).
      final rides = tester
          .element(find.byType(OnTripCards))
          .read<UpcomingRidesCubit>();
      rides.emit(
        rides.state.copyWith(
          rides: [
            for (var i = 0; i < count; i++) underway('u$i'),
            ...?rides.state.rides,
          ],
        ),
      );
      await tester.pumpAndSettle();

      Future<void> expectClear(Key scrollView, Key lastItem) async {
        final position = tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byKey(scrollView),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position;
        // Lazy lists learn their full extent while scrolling.
        for (var i = 0; i < listed; i++) {
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
        }
        await tester.pump(AppMotion.slower);
        final cards = find.byType(OnTripCards);
        // Without a ride the (empty) card sits right on the nav bar.
        final limit = tester.getTopLeft(cards).dy;
        expect(tester.getSize(cards).height, count == 0 ? 0 : greaterThan(0));
        expect(
          limit,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(AppBottomNavBar)).dy),
        );
        expect(
          tester.getBottomLeft(find.byKey(lastItem)).dy,
          lessThanOrEqualTo(limit),
          reason: '$lastItem',
        );
      }

      Future<void> open(Key tab) async {
        await tester.tap(find.byKey(tab));
        await tester.pumpAndSettle();
      }

      await expectClear(
        RidesWidgetKeys.scrollView,
        RidesWidgetKeys.rideCard(last),
      );
      for (final tab in ['completed', 'cancelled']) {
        await open(CommonWidgetKeys.segment(tab));
        await expectClear(
          HistoryWidgetKeys.scrollView(tab),
          HistoryWidgetKeys.rideCard(last),
        );
      }
      await open(CommonWidgetKeys.bottomNavTab('earnings'));
      await expectClear(
        EarningsWidgetKeys.scrollView,
        EarningsWidgetKeys.transactionCard(last),
      );
      await open(CommonWidgetKeys.bottomNavTab('settings'));
      await expectClear(
        SettingsWidgetKeys.scrollView,
        SettingsWidgetKeys.logoutButton,
      );
      // Stops the carousel's timer.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  group('OnTripCards', () {
    late List<String> opened;

    Future<void> pumpCards(WidgetTester tester, List<Ride> rides) async {
      opened = [];
      useRides(rides);
      await tester.pumpWidget(
        app(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => BlocProvider(
                  create: (_) => getIt<UpcomingRidesCubit>()..load(),
                  child: const Scaffold(
                    // Full width, as the dashboard gives it.
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [OnTripCards()],
                    ),
                  ),
                ),
              ),
              GoRoute(
                path: ActiveRideScreen.routeName,
                builder: (_, state) {
                  opened.add((state.extra! as RideArgs).ride.id);
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(AppMotion.slower);
    }

    testWidgets('one ride: a single card; a tap opens it and checks it', (
      tester,
    ) async {
      await pumpCards(tester, [
        underway('a', type: BookingType.hourly),
        const Ride(id: 'later', status: BookingStatus.scheduled),
      ]);
      for (final key in [
        DashboardWidgetKeys.onTripCard('a'),
        DashboardWidgetKeys.onTripBookingType('a'),
        DashboardWidgetKeys.onTripRoute('a'),
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      expect(find.byKey(DashboardWidgetKeys.onTripCarousel), findsNothing);
      expect(find.text('Hourly · 3 hours'), findsOneWidget);
      expect(find.text('Drop-off a'), findsNothing, reason: 'hourly');

      await tester.tap(find.byKey(DashboardWidgetKeys.onTripCard('a')));
      await tester.pumpAndSettle();
      expect(opened, ['a']);
      expect(updates.rechecked, ['a']);
    });

    testWidgets('several rides: a carousel that moves on by itself', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCards(tester, [underway('a'), underway('b')]);
      expect(find.byKey(DashboardWidgetKeys.onTripCarousel), findsOneWidget);
      final a = find.byKey(DashboardWidgetKeys.onTripCard('a'));
      final b = find.byKey(DashboardWidgetKeys.onTripCard('b'));
      expect(
        tester.getTopLeft(a.first).dx,
        lessThan(tester.getTopLeft(b.first).dx),
      );

      // The invisible sizing copies are not read out.
      expect(find.semantics.byLabel(RegExp('Drop-off a')).evaluate().length, 1);

      await tester.pump(AppMotion.carouselInterval);
      await tester.pump();
      await tester.pump(AppMotion.slow);
      await tester.pump(AppMotion.slow);
      expect(tester.getTopLeft(b.first).dx, AppSpacing.screenHorizontal);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  final onTripRide = underway('b').withStatus(BookingStatus.onTrip);
  for (final (name, rides, expected) in [
    ('none: stays', <Ride>[], <String>[]),
    ('one: Active Ride', [underway('a')], ['a']),
    ('several, one on trip: that one', [underway('a'), onTripRide], ['b']),
    (
      'several, none on trip: Ongoing Rides',
      [underway('a'), underway('b')],
      ['ongoing'],
    ),
  ]) {
    testWidgets('launch with rides under way, $name', (tester) async {
      useRides(rides);
      final opened = <String>[];
      await tester.pumpWidget(
        app(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => BlocProvider(
                  create: (_) => getIt<UpcomingRidesCubit>()..load(),
                  child: const ActiveRideResumer(child: SizedBox.shrink()),
                ),
              ),
              GoRoute(
                path: ActiveRideScreen.routeName,
                builder: (_, state) {
                  opened.add((state.extra! as RideArgs).ride.id);
                  return const SizedBox.shrink();
                },
              ),
              GoRoute(
                path: OngoingRidesScreen.routeName,
                builder: (_, state) {
                  expect(state.extra, isA<UpcomingRidesCubit>());
                  opened.add('ongoing');
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(opened, expected);
    });
  }

  testWidgets('rides under way open only after the permission dialogs', (
    tester,
  ) async {
    useRides([underway('a'), underway('b')]);
    final permissions =
        getIt<BaseDriverPermissionService>() as FakeDriverPermissionService
          ..asking = Completer<void>();
    await tester.pumpWidget(app(dashboard()));
    await tester.pump(AppMotion.slow);
    await tester.pump(AppMotion.slow);
    // The rides are here, but the dialogs are still open.
    final context = tester.element(find.byType(OnTripCards));
    expect(context.read<UpcomingRidesCubit>().state.underway, hasLength(2));
    expect(permissions.requests, 1);
    expect(find.byKey(RidesWidgetKeys.ongoingPage), findsNothing);

    permissions.asking!.complete();
    await tester.pump();
    await tester.pump(AppMotion.slow);
    await tester.pump(AppMotion.slow);
    expect(find.byKey(RidesWidgetKeys.ongoingPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a refresh after a cached start does not open a ride', (
    tester,
  ) async {
    useRides([underway('a')]);
    final rides = getIt<UpcomingRidesCubit>();
    rides.emit(rides.state.copyWith(rides: const []));
    final opened = <String>[];
    await tester.pumpWidget(
      app(
        GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => BlocProvider.value(
                value: rides,
                child: const ActiveRideResumer(child: SizedBox.shrink()),
              ),
            ),
            GoRoute(
              path: ActiveRideScreen.routeName,
              builder: (_, _) {
                opened.add('active');
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await rides.refresh();
    await tester.pumpAndSettle();
    expect(rides.state.underway, hasLength(1));
    expect(opened, isEmpty);
  });
}
