import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_offer.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_vehicle.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/args/ride_args.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_offer/ride_offer_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_watch/ride_watch_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_details_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/ride_offer_gate.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/ride_request_card.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/upcoming_rides_list.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

Ride _offer(String id, {Duration? expiresIn, int round = 0}) => Ride(
  id: id,
  pickup: 'Pickup $id',
  dropOff: 'Drop',
  driverAmount: 40,
  vehicle: const RideVehicle(id: 'v1', name: 'Sedan'),
  dispatch: RideDispatch(
    driverStatus: DriverStatus.assigned,
    round: round,
    offerExpiresAt: expiresIn == null ? null : DateTime.now().add(expiresIn),
  ),
);

Ride _timedOffer(String id, {int seconds = 20}) => _offer(id).withDispatch(
  RideDispatch(
    driverStatus: DriverStatus.assigned,
    offer: RideOffer(
      endsAt: DateTime.now().add(Duration(seconds: seconds)),
      durationSeconds: 30,
      remainingSeconds: seconds,
    ),
  ),
);

void main() {
  late FakeRideUpdatesRepository updates;
  late FakeRidesRepository rides;

  setUp(() async {
    await setUpAuthScreens();
    updates = FakeRideUpdatesRepository();
  });
  tearDown(getIt.reset);

  /// The gate under a pushed screen, as when e.g. a chat is open.
  late UpcomingRidesCubit upcoming;

  Future<void> pumpGate(
    WidgetTester tester, {
    Exception? error,
    List<Ride> listed = const [],
  }) async {
    rides = FakeRidesRepository(error: error);
    upcoming = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(FakeRidesRepository(rides: listed)),
      rideUpdates: fakeRideUpdates(updates),
    );
    addTearDown(upcoming.close);
    void drop<T extends Object>() {
      if (getIt.isRegistered<T>()) getIt.unregister<T>();
    }

    drop<RideAssignmentCubit>();
    drop<RideOfferCubit>();
    drop<RideWatchCubit>();
    getIt
      ..registerFactory(
        () => RideAssignmentCubit(
          ridesUseCase: RidesUseCase(rides),
          rideUpdates: fakeRideUpdates(),
        ),
      )
      ..registerFactory(
        () => RideOfferCubit(rideUpdates: fakeRideUpdates(updates)),
      )
      ..registerFactoryParam<RideWatchCubit, Ride, void>(
        (ride, _) =>
            RideWatchCubit(ride: ride, rideUpdates: fakeRideUpdates(updates)),
      );
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        navigatorKey: navigator,
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider.value(
          value: upcoming,
          child: const RideOfferGate(child: Scaffold()),
        ),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
    );
    await tester.pumpAndSettle();
  }

  final dialog = find.byKey(RidesWidgetKeys.offerDialog);

  Future<void> offer(WidgetTester tester, Ride ride) async {
    updates.add(RideChanged(ride));
    await tester.pumpAndSettle();
  }

  testWidgets('RidesWidgetKeys are wired in the offer dialog', (tester) async {
    await pumpGate(tester);
    await offer(tester, _offer('a'));
    for (final key in [
      RidesWidgetKeys.offerDialog,
      RidesWidgetKeys.offerCloseButton,
      RidesWidgetKeys.offerDateTimeText,
      RidesWidgetKeys.offerRouteBox,
      RidesWidgetKeys.offerEarningRow,
      RidesWidgetKeys.offerVehicleRow,
      RidesWidgetKeys.offerRejectButton,
      RidesWidgetKeys.offerAcceptButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('outside tap and back close it; an offer shows only once, also '
      'after a restart', (tester) async {
    await pumpGate(tester);
    await offer(tester, _offer('a'));
    expect(dialog, findsOneWidget);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    await offer(tester, _offer('a'));
    expect(dialog, findsNothing);

    await offer(tester, _offer('b'));
    expect(dialog, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(rides.calls, isEmpty);

    await pumpGate(tester);
    await offer(tester, _offer('a'));
    expect(dialog, findsNothing);
  });

  testWidgets('a later dispatch round of the same ride shows again, once', (
    tester,
  ) async {
    await pumpGate(tester);
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerCloseButton));
    await tester.pumpAndSettle();
    await offer(tester, _offer('a', round: 1));
    expect(dialog, findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.offerCloseButton));
    await tester.pumpAndSettle();
    await offer(tester, _offer('a', round: 1));
    expect(dialog, findsNothing);
  });

  testWidgets('a fetched Upcoming list shows its open offers not seen yet', (
    tester,
  ) async {
    await pumpGate(
      tester,
      listed: [
        _offer('a', round: 1),
        _offer('old', expiresIn: const Duration(minutes: -1)),
      ],
    );
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerCloseButton));
    await tester.pumpAndSettle();
    await upcoming.refresh();
    await tester.pumpAndSettle();
    expect(find.text('Pickup a'), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.offerCloseButton));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    await upcoming.refresh();
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('offers queue; one withdrawn while waiting is skipped', (
    tester,
  ) async {
    await pumpGate(tester);
    await offer(tester, _offer('a'));
    await offer(tester, _offer('b'));
    await offer(tester, _offer('c'));
    updates.add(const RideRemoved('b', RideRemovalReason.cancelled));
    expect(find.text('Pickup a'), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.offerCloseButton));
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    expect(find.text('Pickup c'), findsOneWidget);
  });

  testWidgets('accept sends the answer, closes and updates the list', (
    tester,
  ) async {
    await pumpGate(tester);
    final list = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(FakeRidesRepository(rides: [_offer('a')])),
      rideUpdates: fakeRideUpdates(updates),
    );
    addTearDown(list.close);
    await list.load();
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerAcceptButton));
    await tester.pumpAndSettle();
    expect(rides.calls, ['accept:a']);
    expect(dialog, findsNothing);
    expect(list.state.rides?.single.dispatch.driverStatus, DriverStatus.accept);
  });

  testWidgets('reject confirms first, then closes and leaves the list', (
    tester,
  ) async {
    await pumpGate(tester);
    final list = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(FakeRidesRepository(rides: [_offer('a')])),
      rideUpdates: fakeRideUpdates(updates),
    );
    addTearDown(list.close);
    await list.load();
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerRejectButton));
    await tester.pumpAndSettle();
    expect(rides.calls, isEmpty);
    await tester.tap(find.byKey(RidesWidgetKeys.rejectConfirmButton));
    await tester.pumpAndSettle();
    expect(rides.calls, ['reject:a']);
    expect(dialog, findsNothing);
    expect(list.state.rides, isEmpty);
  });

  testWidgets('a failed answer keeps it open and rechecks the ride', (
    tester,
  ) async {
    await pumpGate(tester, error: Exception('taken'));
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerAcceptButton));
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    expect(updates.rechecked, ['a']);
    updates.add(const RideRemoved('a', RideRemovalReason.unavailable));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('withdrawn under the reject confirm: only the offer closes', (
    tester,
  ) async {
    await pumpGate(tester);
    await offer(tester, _offer('a'));
    await tester.tap(find.byKey(RidesWidgetKeys.offerRejectButton));
    await tester.pumpAndSettle();
    updates.add(const RideRemoved('a', RideRemovalReason.cancelled));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    await tester.tap(find.byKey(RidesWidgetKeys.rejectConfirmButton));
    await tester.pumpAndSettle();
    expect(rides.calls, isEmpty);
  });

  testWidgets('expired offers never show; an open one closes on expiry', (
    tester,
  ) async {
    await pumpGate(tester);
    await offer(tester, _offer('old', expiresIn: const Duration(minutes: -1)));
    expect(dialog, findsNothing);
    await offer(tester, _offer('a', expiresIn: const Duration(minutes: 1)));
    expect(dialog, findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('the dialog counts down and closes at zero', (tester) async {
    await pumpGate(tester);
    await offer(tester, _timedOffer('a'));
    final text = find.byKey(RidesWidgetKeys.offerCountdownText);
    String shown() => tester.widget<Text>(text).data!;
    expect(shown(), startsWith('Respond in 00:'));
    final first = shown();
    await tester.pump(const Duration(seconds: 2));
    expect(shown(), isNot(first));
    expect(dialog, findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('the card reports expiry once, after an answer in flight', (
    tester,
  ) async {
    var expired = 0;
    final ride = _timedOffer('a', seconds: 5);
    Future<void> pumpCard({DriverStatus? sending}) => tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RideRequestCard(
              ride: ride,
              sending: sending,
              onAccept: () {},
              onReject: () {},
              onExpired: () => expired++,
            ),
          ),
        ),
      ),
    );
    await pumpCard(sending: DriverStatus.accept);
    await tester.pump();
    expect(
      find.byKey(RidesWidgetKeys.requestCardCountdownText('a')),
      findsOneWidget,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(expired, 0);
    await pumpCard();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(expired, 1);
  });

  testWidgets('Ride Request counts down, waits under a dialog, then leaves', (
    tester,
  ) async {
    await pumpGate(tester);
    getIt
      ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
      ..registerFactoryParam<RideRouteCubit, String, void>(
        (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
      );
    final router = GoRouter(
      initialLocation: '/request',
      routes: [
        GoRoute(
          path: '/request',
          builder: (_, _) =>
              RideDetailsScreen(ride: _timedOffer('a', seconds: 5)),
        ),
        GoRoute(
          path: Uri.parse(RoutePaths.upcomingRides).path,
          builder: (_, _) => const Scaffold(body: Text('upcoming')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
    await tester.pump();
    final countdown = find.byKey(RidesWidgetKeys.requestCountdownText);
    expect(countdown, findsOneWidget);
    final link = find.byKey(RidesWidgetKeys.requestRejectLink);
    await tester.ensureVisible(link);
    await tester.tap(link);
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byKey(RidesWidgetKeys.rejectConfirmButton), findsOneWidget);
    expect(countdown, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('upcoming'), findsOneWidget);
    expect(rides.calls, isEmpty);
  });

  group('accepting opens Active Ride', () {
    Ride scheduled(String id) => Ride(
      id: id,
      status: BookingStatus.scheduled,
      pickup: 'Pickup $id',
      scheduledAt: DateTime(2026, 12, 28),
      canStartRide: true,
      dispatch: const RideDispatch(driverStatus: DriverStatus.assigned),
    );
    const underway = Ride(
      id: 'now',
      status: BookingStatus.onTrip,
      dispatch: RideDispatch(driverStatus: DriverStatus.accept),
    );

    Future<void> pumpApp(
      WidgetTester tester,
      List<Ride> listed, {
      Widget home = const UpcomingRidesList(),
    }) async {
      await pumpGate(tester);
      getIt
        ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
        ..registerFactoryParam<RideRouteCubit, String, void>(
          (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
        );
      final list = UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(FakeRidesRepository(rides: listed)),
        rideUpdates: fakeRideUpdates(updates),
      );
      addTearDown(list.close);
      await list.load();
      Widget stub(String name, GoRouterState state) =>
          Scaffold(body: Text('$name ${(state.extra! as RideArgs).ride.id}'));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider.value(
              value: list,
              child: RideOfferGate(child: Scaffold(body: home)),
            ),
          ),

          GoRoute(
            path: ActiveRideScreen.routeName,
            builder: (_, state) => stub('active', state),
          ),
          // An open offer opens the real screen; an answered ride a stub.
          GoRoute(
            path: RideDetailsScreen.routeName,
            builder: (_, state) {
              final args = state.extra! as RideArgs;
              return args.ride.isRequest
                  ? RideDetailsScreen(
                      ride: args.ride,
                      onAnswer: args.onAnswer,
                      onProgress: args.onProgress,
                      hasOtherUnderway: args.hasOtherUnderway,
                    )
                  : stub('details', state);
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    for (final busy in [false, true]) {
      final when = busy ? 'not while another ride is under way' : 'when free';
      List<Ride> listed() => [if (busy) underway, scheduled('a')];

      testWidgets('card, $when', (tester) async {
        await pumpApp(tester, listed());
        await tap(tester, RidesWidgetKeys.acceptButton('a'));
        expect(rides.calls, ['accept:a']);
        expect(find.text('active a'), busy ? findsNothing : findsOneWidget);
      });

      testWidgets('Ride Details offer, $when', (tester) async {
        await pumpApp(tester, listed());
        await tap(tester, RidesWidgetKeys.rideCard('a'));
        await tap(tester, RidesWidgetKeys.requestAcceptButton);
        expect(rides.calls, ['accept:a']);
        expect(find.text(busy ? 'details a' : 'active a'), findsOneWidget);
      });

      testWidgets('offer dialog, $when; the next offer shows on top', (
        tester,
      ) async {
        await pumpApp(tester, listed(), home: const SizedBox.shrink());
        await offer(tester, scheduled('a'));
        await offer(tester, scheduled('b'));
        await tap(tester, RidesWidgetKeys.offerAcceptButton);
        expect(rides.calls, ['accept:a']);
        expect(find.text('active a'), busy ? findsNothing : findsOneWidget);
        expect(dialog.hitTestable(), findsOneWidget);
        expect(find.text('Pickup b'), findsOneWidget);
      });
    }
  });
}
