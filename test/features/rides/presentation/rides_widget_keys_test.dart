import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/location_service/base_location_service.dart';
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
import 'package:driver_lux_enroute/features/rides/presentation/bloc/rate_rider/rate_rider_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_progress/ride_progress_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_tracking/ride_tracking_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_watch/ride_watch_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/rate_rider_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_details_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/ride_request_screen.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/upcoming_rides_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void useRepository(FakeRidesRepository repo) {
    // Registered by the app's DI only; the test harness may not have them.
    void drop<T extends Object>() {
      if (getIt.isRegistered<T>()) getIt.unregister<T>();
    }

    drop<UpcomingRidesCubit>();
    drop<RideAssignmentCubit>();
    drop<RideProgressCubit>();
    drop<RideTrackingCubit>();
    drop<RateRiderCubit>();
    drop<RideWatchCubit>();
    drop<BaseLocationService>();
    getIt
      ..registerFactory(
        () => UpcomingRidesCubit(
          ridesUseCase: RidesUseCase(repo),
          rideUpdates: fakeRideUpdates(),
        ),
      )
      ..registerFactory(
        () => RideAssignmentCubit(ridesUseCase: RidesUseCase(repo)),
      )
      ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
      ..registerFactoryParam<RideRouteCubit, String, void>(
        (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
      )
      ..registerLazySingleton<BaseLocationService>(FakeLocationService.new)
      ..registerFactoryParam<RideProgressCubit, Ride, void>(
        (ride, _) =>
            RideProgressCubit(ride: ride, ridesUseCase: RidesUseCase(repo)),
      )
      ..registerFactoryParam<RideTrackingCubit, String, void>(
        (id, _) => RideTrackingCubit(
          rideId: id,
          locationService: getIt(),
          locationSharing: FakeLocationSharing(),
        ),
      )
      ..registerFactoryParam<RideWatchCubit, Ride, void>(
        (ride, _) => RideWatchCubit(ride: ride, rideUpdates: fakeRideUpdates()),
      )
      ..registerFactoryParam<RateRiderCubit, Ride, void>(
        (ride, _) =>
            RateRiderCubit(ride: ride, ridesUseCase: RidesUseCase(repo)),
      );
  }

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

  testWidgets('RidesWidgetKeys are wired (Active Ride → Rate Rider)', (
    tester,
  ) async {
    final repo = FakeRidesRepository();
    useRepository(repo);
    final accepted = Ride(
      id: id,
      ticketId: 'PK1JCFZJ',
      type: BookingType.pointToPoint,
      status: BookingStatus.arrived,
      pickup: 'Pickup',
      pickupLocation: const GeoPoint(40.75, -73.98),
      dropOff: 'Drop-off',
      dropOffLocation: const GeoPoint(40.76, -73.97),
      scheduledAt: DateTime(2026, 12, 28, 17, 30),
      createdAt: DateTime(2026, 12, 20, 9),
      rider: const RideRider(
        id: 'r1',
        firstName: 'Sam Rider',
        mobile: '+15550100',
        avgRating: 4.5,
      ),
      dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
    );
    final steps = <Ride>[];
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
                  ActiveRideScreen(ride: accepted, onProgress: steps.add),
            ),
            GoRoute(
              path: RateRiderScreen.routeName,
              builder: (_, state) =>
                  RateRiderScreen(ride: (state.extra! as RideArgs).ride),
            ),
            GoRoute(
              path: UpcomingRidesScreen.routeName,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.activePage,
      RidesWidgetKeys.activeMap,
      RidesWidgetKeys.activeTitleText,
      RidesWidgetKeys.activeRiderHeader,
      RidesWidgetKeys.activeChatButton,
      RidesWidgetKeys.activeCallButton,
      RidesWidgetKeys.activeBookingIdText,
      RidesWidgetKeys.activeBookedOnText,
      RidesWidgetKeys.activePickupTimeRow,
      RidesWidgetKeys.activeRouteBox,
      RidesWidgetKeys.activeStepButton,
      RidesWidgetKeys.activeCancelLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Start Trip: the step reaches the list; no Cancel once on the trip.
    final step = find.byKey(RidesWidgetKeys.activeStepButton);
    await tester.ensureVisible(step);
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(repo.calls, ['status:onTrip:$id']);
    expect(steps.single.status, BookingStatus.onTrip);
    expect(find.byKey(RidesWidgetKeys.activeCancelLink), findsNothing);

    // Complete Trip asks first, then Rate Rider replaces Active Ride.
    await tester.ensureVisible(step);
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.completeTripDialog), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.completeTripConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'status:completed:$id');
    expect(find.byKey(RidesWidgetKeys.activePage), findsNothing);
    for (final key in [
      RidesWidgetKeys.ratePage,
      RidesWidgetKeys.rateAppBar,
      RidesWidgetKeys.rateSkipLink,
      RidesWidgetKeys.rateTitleText,
      RidesWidgetKeys.rateBookedOnText,
      RidesWidgetKeys.rateRatingBar,
      RidesWidgetKeys.rateRiderHeader,
      RidesWidgetKeys.rateRemarksField,
      RidesWidgetKeys.rateSubmitButton,
      CommonWidgetKeys.ratingStar(4),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Four stars and a remark → Submit sends the rating.
    await tester.tap(find.byKey(CommonWidgetKeys.ratingStar(4)));
    await tester.enterText(
      find.byKey(RidesWidgetKeys.rateRemarksField),
      'Polite',
    );
    await tester.tap(find.byKey(RidesWidgetKeys.rateSubmitButton));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'rate:4:$id');
    expect(find.byKey(RidesWidgetKeys.ratePage), findsNothing);
  });

  testWidgets('Ride Details shows Go to Ride for an accepted ride', (
    tester,
  ) async {
    useRepository(FakeRidesRepository());
    await tester.pumpWidget(
      authApp(
        RideDetailsScreen(
          ride: Ride(
            id: id,
            status: BookingStatus.scheduled,
            pickup: 'Pickup',
            scheduledAt: DateTime(2026, 12, 28, 17, 30),
            dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.detailsGoToRideButton), findsOneWidget);
  });

  testWidgets('Upcoming Rides resumes a ride under way, once', (tester) async {
    final repo = FakeRidesRepository(
      rides: [
        Ride(
          id: id,
          status: BookingStatus.enRoute,
          pickup: 'Pickup',
          scheduledAt: DateTime(2026, 12, 28, 17, 30),
          dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
        ),
      ],
    );
    useRepository(repo);
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const UpcomingRidesScreen()),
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
    await tester.pumpAndSettle();
    expect(opened, [id]);
  });
}
