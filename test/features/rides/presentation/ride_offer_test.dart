import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_vehicle.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_offer/ride_offer_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_watch/ride_watch_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/ride_offer_gate.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

Ride _offer(String id, {Duration? expiresIn}) => Ride(
  id: id,
  pickup: 'Pickup $id',
  dropOff: 'Drop',
  driverAmount: 40,
  vehicle: const RideVehicle(id: 'v1', name: 'Sedan'),
  dispatch: RideDispatch(
    driverStatus: DriverStatus.assigned,
    offerExpiresAt: expiresIn == null ? null : DateTime.now().add(expiresIn),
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
  Future<void> pumpGate(WidgetTester tester, {Exception? error}) async {
    rides = FakeRidesRepository(error: error);
    void drop<T extends Object>() {
      if (getIt.isRegistered<T>()) getIt.unregister<T>();
    }

    drop<RideAssignmentCubit>();
    drop<RideOfferCubit>();
    drop<RideWatchCubit>();
    getIt
      ..registerFactory(
        () => RideAssignmentCubit(ridesUseCase: RidesUseCase(rides)),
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
        home: const RideOfferGate(child: Scaffold()),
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
}
