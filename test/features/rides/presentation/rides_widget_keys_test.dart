import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/driver_permission_service/driver_permission_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/base_location_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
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
import 'package:driver_lux_enroute/features/rides/presentation/widgets/active_ride_resumer.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/upcoming_rides_list.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_driver_permission_service.dart';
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
        () => RideAssignmentCubit(
          ridesUseCase: RidesUseCase(repo),
          rideUpdates: fakeRideUpdates(),
        ),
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

  /// Cancel / reject on a screen: a centred red link in the button style,
  /// right under [below] (the primary button) when there is one.
  void expectRedLink(WidgetTester tester, Key key, {Key? below}) {
    final link = find.byKey(key);
    final widget = tester.widget<AppTextLink>(link);
    expect(widget.color, AppLightTheme.theme.colorScheme.error);
    expect(widget.style, AppTextStyles.button);
    final screen = tester.getSize(find.byType(MaterialApp));
    expect(tester.getCenter(link).dx, moreOrLessEquals(screen.width / 2));
    if (below != null) {
      expect(
        tester.getTopLeft(link).dy,
        moreOrLessEquals(tester.getBottomLeft(find.byKey(below)).dy),
      );
    }
  }

  /// The list as the dashboard shows it: its cubit and the resumer above.
  Widget upcomingRides() => BlocProvider(
    create: (_) => getIt<UpcomingRidesCubit>()..load(),
    child: const ActiveRideResumer(child: Scaffold(body: UpcomingRidesList())),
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
    await tester.pumpWidget(authApp(upcomingRides()));
    await tester.pumpAndSettle();
    for (final key in [
      RidesWidgetKeys.scrollView,
      RidesWidgetKeys.rideCard(id),
      RidesWidgetKeys.viewDetailsLink(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Go to Ride waits for the start window', (tester) async {
    Ride accepted({required bool canStart}) => Ride(
      id: id,
      status: BookingStatus.scheduled,
      pickup: 'Pickup',
      dropOff: 'Drop-off',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      rideStartAllowedAt: canStart
          ? null
          : DateTime.now().add(const Duration(hours: 2)),
      canStartRide: canStart,
      dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
    );
    useRepository(FakeRidesRepository(rides: [ride]));

    await tester.pumpWidget(
      authApp(RideDetailsScreen(ride: accepted(canStart: false))),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(RidesWidgetKeys.detailsGoToRideButton);
    expect(tester.widget<AppButton>(button).onPressed, isNull);
    expect(find.byKey(RidesWidgetKeys.detailsStartAtText), findsOneWidget);

    // A fresh screen: the open one keeps its ride in its own cubit.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      authApp(RideDetailsScreen(ride: accepted(canStart: true))),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(button).onPressed, isNotNull);
    expect(find.byKey(RidesWidgetKeys.detailsStartAtText), findsNothing);
  });

  testWidgets('an overdue ride shows the Overdue chip', (tester) async {
    final overdue = Ride(
      id: id,
      status: BookingStatus.scheduled,
      isOverdue: true,
      pickup: 'Pickup',
      dropOff: 'Drop-off',
      scheduledAt: DateTime(2026, 12, 28, 17, 30),
    );
    useRepository(FakeRidesRepository(rides: [overdue]));
    await tester.pumpWidget(authApp(upcomingRides()));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.overdueBadge(id)), findsOneWidget);
    expect(find.byKey(RidesWidgetKeys.statusLabel(id)), findsOneWidget);

    await tester.pumpWidget(authApp(RideDetailsScreen(ride: overdue)));
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.detailsOverdueBadge), findsOneWidget);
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
      createdAt: DateTime(2026, 12, 20, 9),
      isAirportBooking: true,
      isMeetAndGreetService: true,
      meetAndGreetUserName: 'Sam',
      airportTerminalDetails: 'T4',
      flightNumber: 'AA100',
      hasBoosterSeat: true,
      fare: const RideFare(bookedHours: 2),
      vehicle: const RideVehicle(id: 'v1', name: 'First Class'),
      rider: const RideRider(
        id: 'r1',
        firstName: 'Sam Rider',
        mobile: '+15550100',
      ),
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
      RidesWidgetKeys.detailsChatButton,
      RidesWidgetKeys.detailsChatUnreadBadge,
      RidesWidgetKeys.detailsCallButton,
      RidesWidgetKeys.detailsVehicleRow,
      RidesWidgetKeys.detailsRouteBox,
      RidesWidgetKeys.detailsBookingIdRow,
      RidesWidgetKeys.detailsBookedOnRow,
      RidesWidgetKeys.detailsAirportCard,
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

    expect(find.byKey(RidesWidgetKeys.detailsGoToRideButton), findsNothing);
    expectRedLink(tester, RidesWidgetKeys.detailsCancelRideButton);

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

  testWidgets('Cancel Ride is a red link right under Go to Ride', (
    tester,
  ) async {
    useRepository(FakeRidesRepository());
    const accepted = Ride(
      id: id,
      status: BookingStatus.scheduled,
      pickup: 'Pickup',
      dispatch: RideDispatch(driverStatus: DriverStatus.accept),
    );
    await tester.pumpWidget(authApp(const RideDetailsScreen(ride: accepted)));
    await tester.pumpAndSettle();
    expectRedLink(
      tester,
      RidesWidgetKeys.detailsCancelRideButton,
      below: RidesWidgetKeys.detailsGoToRideButton,
    );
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
    await tester.pumpWidget(authApp(upcomingRides()));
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

    // Reject is a red link under Accept, not a second button.
    final accept = tester.getRect(
      find.byKey(RidesWidgetKeys.acceptButton(offerId)),
    );
    final reject = find.byKey(RidesWidgetKeys.rejectButton(offerId));
    expect(tester.widget(reject), isA<AppTextLink>());
    expect(tester.getTopLeft(reject).dy, greaterThanOrEqualTo(accept.bottom));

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
    await tester.pumpWidget(authApp(upcomingRides()));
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
                  RideDetailsScreen(ride: request, onAnswer: answers.add),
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

    expectRedLink(
      tester,
      RidesWidgetKeys.requestRejectLink,
      below: RidesWidgetKeys.requestAcceptButton,
    );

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
              path: RoutePaths.history,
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
      RidesWidgetKeys.activeChatUnreadBadge,
      RidesWidgetKeys.activeCallButton,
      RidesWidgetKeys.activeBookingIdText,
      RidesWidgetKeys.activeBookedOnText,
      RidesWidgetKeys.activePickupTimeRow,
      RidesWidgetKeys.activeRouteBox,
      RidesWidgetKeys.activeOpenInMapsButton,
      RidesWidgetKeys.activeStepButton,
      RidesWidgetKeys.activeCancelLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Cancel asks first; closing the dialog keeps the ride.
    final cancel = find.byKey(RidesWidgetKeys.activeCancelLink);
    expectRedLink(
      tester,
      RidesWidgetKeys.activeCancelLink,
      below: RidesWidgetKeys.activeStepButton,
    );
    await tester.ensureVisible(cancel);
    await tester.pump();
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.cancelDialog), findsOneWidget);
    await tester.tap(find.byKey(CommonWidgetKeys.closeButton));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    // Start Ride: the step reaches the list; no Cancel once on the trip.
    final step = find.byKey(RidesWidgetKeys.activeStepButton);
    await tester.ensureVisible(step);
    await tester.pump();
    // Not sent while location or notifications are off.
    final permissions =
        getIt<BaseDriverPermissionService>() as FakeDriverPermissionService
          ..allowed = false;
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(permissions.rideChecks, 1);
    expect(repo.calls, isEmpty);
    permissions.allowed = true;
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(repo.calls, ['status:onTrip:$id']);
    expect(steps.single.status, BookingStatus.onTrip);
    expect(find.byKey(RidesWidgetKeys.activeCancelLink), findsNothing);

    // Complete Ride asks first, then Rate Rider replaces Active Ride.
    await tester.ensureVisible(step);
    await tester.pump();
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(find.byKey(RidesWidgetKeys.completeTripDialog), findsOneWidget);
    await tester.tap(find.byKey(RidesWidgetKeys.completeTripConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'status:completed:$id');
    // Only Enroute and Start Ride check them.
    expect(permissions.rideChecks, 2);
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
            GoRoute(path: '/', builder: (_, _) => upcomingRides()),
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
