import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/motion/motion.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/args/ride_args.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ongoing_rides/ongoing_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_list/ride_list_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ongoing_rides_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_details_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  late FakeRideUpdatesRepository updates;
  late FakeRidesRepository repo;
  late List<Ride> server;

  Ride ride(String id, BookingStatus status) => Ride(
    id: id,
    status: status,
    pickup: 'Pickup $id',
    dropOff: 'Drop-off $id',
    dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
  );

  OngoingRidesCubit ongoing() => OngoingRidesCubit(
    ridesUseCase: RidesUseCase(repo),
    rideUpdates: fakeRideUpdates(updates),
  );

  List<String>? ids(OngoingRidesCubit cubit) =>
      cubit.state.rides?.map((r) => r.id).toList();

  setUp(() async {
    await setUpAuthScreens();
    updates = FakeRideUpdatesRepository();
    server = [ride('a', BookingStatus.enRoute)];
    repo = FakeRidesRepository(rides: server);
  });
  tearDown(getIt.reset);

  test('opens with the cache and always reloads time=present', () async {
    final first = ongoing();
    await first.load();
    await first.close();

    server
      ..clear()
      ..add(ride('b', BookingStatus.onTrip));
    final second = ongoing();
    expect(ids(second), ['a']);
    await second.load();
    expect(ids(second), ['b']);
    expect(repo.calls, ['list:present:0', 'list:present:0']);
    await second.close();
  });

  test('a ride just started shows before the reload answers', () async {
    final cubit = ongoing()
      ..showKnown(
        RideListState(
          rides: [
            ride('new', BookingStatus.enRoute),
            ride('later', BookingStatus.scheduled),
          ],
        ),
      );
    final reload = cubit.load();
    expect(ids(cubit), ['new']);
    expect(cubit.state.isFirstLoad, isFalse, reason: 'no skeleton');
    await reload;
    expect(ids(cubit), ['a']);
    // Nothing loaded there: the own cache stays.
    cubit.showKnown(const RideListState());
    expect(ids(cubit), ['a']);
    await cubit.close();
  });

  test('known rides merge into the cache, which never shrinks', () async {
    server.add(ride('b', BookingStatus.enRoute));
    final cubit = ongoing();
    await cubit.load();
    cubit.showKnown(RideListState(rides: [ride('b', BookingStatus.arrived)]));
    expect(ids(cubit), ['a', 'b']);
    expect(cubit.state.rides?.last.status, BookingStatus.arrived);
    await cubit.close();
  });

  test('no cache and nothing known: the skeleton, not the empty state', () {
    final cubit = ongoing()..showKnown(const RideListState(rides: []));
    expect(cubit.state.isFirstLoad, isTrue);
    addTearDown(cubit.close);
  });

  test('pushes: a step replaces, an ended ride leaves, a scheduled ride '
      'never shows or reloads', () async {
    final cubit = ongoing();
    await cubit.load();
    updates.add(RideChanged(ride('a', BookingStatus.arrived)));
    expect(cubit.state.rides?.single.status, BookingStatus.arrived);
    updates.add(RideChanged(ride('s', BookingStatus.scheduled)));
    expect(ids(cubit), ['a']);
    expect(repo.calls, hasLength(1));
    updates.add(RideChanged(ride('a', BookingStatus.completed)));
    expect(ids(cubit), isEmpty);
    await cubit.close();
  });

  testWidgets('keys are wired; card and link open the ride, whose steps reach '
      'both lists; a ride started elsewhere joins', (tester) async {
    await getIt.unregister<OngoingRidesCubit>();
    getIt.registerFactory(ongoing);
    final upcoming = getIt<UpcomingRidesCubit>();
    // Not awaited in the body: that never completes in the test's fake time.
    addTearDown(upcoming.close);
    upcoming.emit(upcoming.state.copyWith(rides: [...server]));
    final opened = <String, RideArgs>{};
    GoRoute target(String path) => GoRoute(
      path: path,
      builder: (_, state) {
        opened[path] = state.extra! as RideArgs;
        return const SizedBox.shrink();
      },
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider.value(
            value: upcoming,
            child: const OngoingRidesScreen(),
          ),
        ),
        target(ActiveRideScreen.routeName),
        target(RideDetailsScreen.routeName),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(RidesWidgetKeys.ongoingRideCard('a'));
    expect(find.byKey(RidesWidgetKeys.ongoingPage), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.ongoingScrollView), findsOneWidget);
    expect(card, findsOneWidget);
    expect(
      find.ancestor(of: card, matching: find.byType(EntranceAnimation)),
      findsNothing,
      reason: 'the page transition brings the cards in',
    );
    // One gap under the app bar, not the scaffold's and the list's.
    expect(
      tester.getTopLeft(card).dy - tester.getBottomLeft(find.byType(AppBar)).dy,
      AppSpacing.md,
    );

    await tester.tap(find.byKey(RidesWidgetKeys.viewDetailsLink('a')));
    await tester.pumpAndSettle();
    expect(opened.keys, [RideDetailsScreen.routeName]);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(card);
    await tester.pumpAndSettle();
    final args = opened[ActiveRideScreen.routeName]!;

    server.add(ride('b', BookingStatus.enRoute));
    upcoming.emit(upcoming.state.copyWith(rides: [...server]));
    await tester.pumpAndSettle();
    server.removeAt(0);
    args.onProgress!(ride('a', BookingStatus.completed));
    router.pop();
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.byKey(RidesWidgetKeys.ongoingRideCard('b')), findsOneWidget);
    expect(upcoming.state.rides?.map((r) => r.id), ['b']);

    updates.add(const RideRemoved('b', RideRemovalReason.unavailable));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.ongoingEmptyState), findsOneWidget);
  });
}
