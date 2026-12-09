import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/fare_details.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_cancellation.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_rider.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_vehicle.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/args/ride_args.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_details_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_request_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/upcoming_rides_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void useRepository(FakeRidesRepository repo) => getIt
    ..unregister<UpcomingRidesCubit>()
    ..unregister<RideAssignmentCubit>()
    ..registerFactory(
      () => UpcomingRidesCubit(ridesUseCase: RidesUseCase(repo)),
    )
    ..registerFactory(
      () => RideAssignmentCubit(ridesUseCase: RidesUseCase(repo)),
    )
    ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
    ..registerFactoryParam<RideRouteCubit, String, void>(
      (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
    );

  const id = 'b1';
  final ride = Ride(
    id: id,
    pickup: 'Pickup',
    dropOff: 'Drop-off',
    scheduledAt: DateTime(2026, 12, 28, 17, 30),
  );

  testWidgets('RidesWidgetKeys are wired (Upcoming Rides)', (tester) async {
    useRepository(FakeRidesRepository(rides: [ride]));
    await tester.pumpWidget(authApp(const UpcomingRidesScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.page,
      RidesWidgetKeys.scrollView,
      RidesWidgetKeys.rideCard(id),
      RidesWidgetKeys.viewDetailsLink(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('RidesWidgetKeys are wired (Ride Details)', (tester) async {
    final repo = FakeRidesRepository(rides: [ride]);
    useRepository(repo);
    final full = Ride(
      id: id,
      ticketId: 'PK1JCFZJ',
      status: BookingStatus.scheduled,
      note: 'Gate 4',
      pickup: 'Pickup',
      pickupLocation: const GeoPoint(40.75, -73.98),
      dropOff: 'Drop-off',
      dropOffLocation: const GeoPoint(40.76, -73.97),
      scheduledAt: DateTime(2026, 12, 28, 17, 30),
      isAirportBooking: true,
      isMeetAndGreetService: true,
      meetAndGreetUserName: 'Sam',
      airportTerminalDetails: 'T4',
      flightNumber: 'AA100',
      hasBoosterSeat: true,
      fare: const RideFare(bookedHours: 2),
      vehicle: const RideVehicle(id: 'v1', name: 'First Class'),
      rider: const RideRider(firstName: 'Sam Rider', mobile: '+15550100'),
      fareDetails: const FareDetails(
        total: 60,
        subtotal: 70,
        totalDiscount: 10,
        charges: [FareCharge(key: 'baseFare', label: 'Base fare', amount: 70)],
        discounts: [FareCharge(key: 'coupon', label: 'Coupon', amount: 10)],
      ),
    );
    await tester.pumpWidget(authApp(RideDetailsScreen(ride: full)));
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.detailsPage,
      RidesWidgetKeys.detailsMap,
      RidesWidgetKeys.detailsDateTimeText,
      RidesWidgetKeys.detailsStatusLabel,
      RidesWidgetKeys.detailsRiderTile,
      RidesWidgetKeys.detailsVehicleRow,
      RidesWidgetKeys.detailsRouteBox,
      RidesWidgetKeys.detailsBookingIdRow,
      RidesWidgetKeys.detailsHoursRow,
      RidesWidgetKeys.detailsTerminalRow,
      RidesWidgetKeys.detailsFlightNumberRow,
      RidesWidgetKeys.detailsMeetAndGreetRow,
      RidesWidgetKeys.detailsMeetAndGreetNameRow,
      RidesWidgetKeys.detailsBoosterSeatRow,
      RidesWidgetKeys.detailsNotesText,
      RidesWidgetKeys.detailsFareRow('baseFare'),
      RidesWidgetKeys.detailsFareSubtotalRow,
      RidesWidgetKeys.detailsFareRow('coupon'),
      RidesWidgetKeys.detailsFareTotalRow,
      RidesWidgetKeys.detailsCancelRideButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Cancel Ride → confirm → the cancel call is sent.
    await tester.ensureVisible(
      find.byKey(RidesWidgetKeys.detailsCancelRideButton),
    );
    await tester.tap(find.byKey(RidesWidgetKeys.detailsCancelRideButton));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.cancelDialog), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.cancelConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls, ['cancel:$id']);
  });

  testWidgets('a cancelled ride shows who cancelled, and no Cancel Ride', (
    tester,
  ) async {
    useRepository(FakeRidesRepository());
    final cancelled = Ride(
      id: id,
      status: BookingStatus.cancelled,
      pickup: 'Pickup',
      cancellation: RideCancellation(
        cancelledBy: CancelledBy.user,
        cancelledAt: DateTime(2026, 12, 27, 9),
        reason: 'Plans changed',
      ),
    );
    await tester.pumpWidget(authApp(RideDetailsScreen(ride: cancelled)));
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.detailsCancelledByRow,
      RidesWidgetKeys.detailsCancelledAtRow,
      RidesWidgetKeys.detailsCancellationReasonRow,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.byKey(RidesWidgetKeys.detailsCancelRideButton), findsNothing);
  });

  testWidgets('a ride request in the list is accepted or rejected', (
    tester,
  ) async {
    const offerId = 'o1';
    const offer = Ride(
      id: offerId,
      pickup: 'Pickup',
      dispatch: RideDispatch(driverStatus: DriverStatus.assigned),
    );
    final repo = FakeRidesRepository(rides: [ride, offer]);
    useRepository(repo);
    await tester.pumpWidget(authApp(const UpcomingRidesScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.rideCard(offerId),
      RidesWidgetKeys.requestBadge(offerId),
      RidesWidgetKeys.acceptButton(offerId),
      RidesWidgetKeys.rejectButton(offerId),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Only the request has Accept; the accepted ride has its details link.
    expect(find.byKey(RidesWidgetKeys.acceptButton(id)), findsNothing);
    expect(find.byKey(RidesWidgetKeys.viewDetailsLink(offerId)), findsNothing);

    // Reject → confirm → sent, and the request leaves the list.
    await tester.tap(find.byKey(RidesWidgetKeys.rejectButton(offerId)));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.rejectDialog), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.rejectConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'reject:$offerId');
    expect(find.byKey(RidesWidgetKeys.rideCard(offerId)), findsNothing);
  });

  testWidgets('accepting a request turns it into an upcoming ride', (
    tester,
  ) async {
    const offer = Ride(
      id: id,
      pickup: 'Pickup',
      dispatch: RideDispatch(driverStatus: DriverStatus.assigned),
    );
    final repo = FakeRidesRepository(rides: [offer]);
    useRepository(repo);
    await tester.pumpWidget(authApp(const UpcomingRidesScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RidesWidgetKeys.acceptButton(id)));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'accept:$id');
    expect(find.byKey(RidesWidgetKeys.acceptButton(id)), findsNothing);
    expect(find.byKey(RidesWidgetKeys.viewDetailsLink(id)), findsOneWidget);
  });

  testWidgets('RidesWidgetKeys are wired (Ride Request)', (tester) async {
    final repo = FakeRidesRepository();
    useRepository(repo);
    const request = Ride(
      id: id,
      type: BookingType.pointToPoint,
      note: 'Gate 4',
      pickup: 'Pickup',
      pickupLocation: GeoPoint(40.75, -73.98),
      dropOff: 'Drop-off',
      dropOffLocation: GeoPoint(40.76, -73.97),
      hasBoosterSeat: true,
      driverAmount: 42,
      fare: RideFare(estimatedTimeTakenSecs: 1500, estimatedMilesCovered: 8),
      rider: RideRider(firstName: 'Rider'),
      vehicle: RideVehicle(id: 'v1', name: 'Sedan'),
      dispatch: RideDispatch(driverStatus: DriverStatus.assigned),
    );
    final answers = <RideAssignmentState>[];
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  RideRequestScreen(ride: request, onAnswer: answers.add),
            ),
            GoRoute(
              path: RideDetailsScreen.routeName,
              builder: (_, state) {
                final args = state.extra! as RideArgs;
                return RideDetailsScreen(
                  ride: args.ride,
                  onAnswer: args.onAnswer,
                );
              },
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.requestPage,
      RidesWidgetKeys.requestMap,
      RidesWidgetKeys.requestDateTimeText,
      RidesWidgetKeys.requestEarningRow,
      RidesWidgetKeys.requestRiderTile,
      RidesWidgetKeys.requestVehicleRow,
      RidesWidgetKeys.requestRouteBox,
      RidesWidgetKeys.requestNoteText,
      RidesWidgetKeys.requestBoosterSeatCheckbox,
      RidesWidgetKeys.requestAcceptButton,
      RidesWidgetKeys.requestRejectLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Reject → confirm → the request is rejected.
    await tester.ensureVisible(find.byKey(RidesWidgetKeys.requestRejectLink));
    await tester.tap(find.byKey(RidesWidgetKeys.requestRejectLink));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RidesWidgetKeys.rejectConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls, ['reject:$id']);

    // The answer reaches the list, and Ride Details replaces the request,
    // with no Cancel Ride for a rejected ride.
    expect(answers.single.action, DriverStatus.reject);
    expect(find.byKey(RidesWidgetKeys.requestPage), findsNothing);
    expect(find.byKey(RidesWidgetKeys.detailsPage), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.detailsCancelRideButton), findsNothing);
  });
}
