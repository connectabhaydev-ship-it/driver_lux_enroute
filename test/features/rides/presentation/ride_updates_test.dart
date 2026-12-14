import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/notification_service/notification_service.dart';
import 'package:driver_lux_enroute/features/rides/data/repositories/ride_updates_repository_impl.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_watch/ride_watch_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_map_services.dart';
import '../../../support/fake_notification_service.dart';
import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

PushNotificationModel _push(String type, String bookingId) =>
    PushNotificationModel.fromData({'type': type, 'bookingId': bookingId});

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  group('RideUpdatesRepositoryImpl', () {
    late FakeNotificationService notifications;
    late FakeRidesRepository rides;
    late RideUpdatesRepositoryImpl repo;

    setUp(() {
      notifications = FakeNotificationService();
      rides = FakeRidesRepository(
        rides: const [Ride(id: 'b1', pickup: 'A')],
      );
      repo = RideUpdatesRepositoryImpl(rides, notifications);
    });
    tearDown(() async {
      await repo.dispose();
      await notifications.close();
    });

    test('nobody listening: no call, the list is marked stale once', () async {
      notifications.pushController.add(_push('driverAssigned', 'b1'));
      await pumpEventQueue();
      expect(rides.calls, isEmpty);
      expect(repo.takeMissed(), isTrue);
      expect(repo.takeMissed(), isFalse);
    });

    test('an offer is fetched for the dialog while no list is open, and the '
        'list is still marked stale', () async {
      final offers = <RideUpdate>[];
      final sub = repo.offerUpdates.listen(offers.add);
      notifications.pushController
        ..add(_push('driverAssigned', 'b1'))
        ..add(_push('rideDestUpdated', 'b1'));
      await pumpEventQueue();
      expect(rides.calls, ['get:b1']);
      expect(offers.single.rideId, 'b1');
      expect(repo.takeMissed(), isTrue);
      await sub.cancel();
    });

    test('a launch offer is fetched once the dialog listens', () async {
      notifications.pushController
        ..add(_push('driverAssigned', 'b1'))
        ..add(_push('driverAssigned', 'b2'))
        ..add(_push('rideCancelledToDriver', 'b2'));
      await pumpEventQueue();
      expect(rides.calls, isEmpty);
      final offers = <RideUpdate>[];
      final sub = repo.offerUpdates.listen(offers.add);
      await pumpEventQueue();
      expect(rides.calls, ['get:b1']);
      expect(offers.single.rideId, 'b1');
      await sub.cancel();
    });

    test('a change fetches the ride; a gone ride is a removal', () async {
      final updates = <RideUpdate>[];
      final sub = repo.updates.listen(updates.add);
      notifications.pushController
        ..add(_push('rideDestUpdated', 'b1'))
        ..add(_push('driverAssigned', 'gone'));
      await pumpEventQueue();
      expect(rides.calls, ['get:b1', 'get:gone']);
      expect((updates[0] as RideChanged).ride.id, 'b1');
      expect((updates[1] as RideRemoved).reason, RideRemovalReason.unavailable);
      await sub.cancel();
    });

    test('cancel, reassign and a closed offer remove without a call; chat is '
        'ignored', () async {
      final updates = <RideUpdate>[];
      final sub = repo.updates.listen(updates.add);
      notifications.pushController
        ..add(_push('rideCancelledToDriver', 'b1'))
        ..add(_push('rideCancelledToAdmin', 'b2'))
        ..add(_push('newMessage', 'b3'))
        ..add(
          PushNotificationModel.fromData(const {
            'type': 'rideOfferClosed',
            'bookingId': 'b4',
            'reason': 'taken',
          }),
        );
      await pumpEventQueue();
      expect(rides.calls, isEmpty);
      expect(
        [for (final u in updates) (u as RideRemoved).reason],
        [
          RideRemovalReason.cancelled,
          RideRemovalReason.reassigned,
          RideRemovalReason.taken,
        ],
      );
      await sub.cancel();
    });
  });

  group('screens follow updates', () {
    const b1 = Ride(id: 'b1', pickup: 'A');

    test('the list replaces, removes, and reloads for a new ride', () async {
      final repo = FakeRidesRepository(rides: const [b1]);
      final updates = FakeRideUpdatesRepository();
      final list = UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(repo),
        rideUpdates: fakeRideUpdates(updates),
      );
      await list.load();
      updates.add(const RideChanged(Ride(id: 'b1', pickup: 'A2')));
      expect(list.state.rides?.single.pickup, 'A2');
      updates.add(const RideChanged(Ride(id: 'new')));
      await pumpEventQueue();
      expect(repo.calls, ['list:future:0', 'list:future:0']);
      updates.add(const RideRemoved('b1', RideRemovalReason.cancelled));
      expect(list.state.rides, isEmpty);
      await list.close();
    });

    test('a launch push reloads the cached list on open', () async {
      final repo = FakeRidesRepository(rides: const [b1]);
      final first = UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(repo),
        rideUpdates: fakeRideUpdates(),
      );
      await first.load();
      await first.close();
      final reopened = UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(repo),
        rideUpdates: fakeRideUpdates(FakeRideUpdatesRepository(missed: true)),
      );
      await reopened.load();
      expect(repo.calls, ['list:future:0', 'list:future:0']);
      await reopened.close();
    });

    test('the watched ride follows its own updates only', () async {
      final updates = FakeRideUpdatesRepository();
      final watch = RideWatchCubit(
        ride: b1,
        rideUpdates: fakeRideUpdates(updates),
      );
      updates
        ..add(const RideRemoved('other', RideRemovalReason.cancelled))
        ..add(const RideChanged(Ride(id: 'b1', pickup: 'A2')));
      expect(watch.state.ride.pickup, 'A2');
      expect(watch.state.removed, isNull);
      updates.add(const RideRemoved('b1', RideRemovalReason.reassigned));
      expect(watch.state.removed?.reason, RideRemovalReason.reassigned);
      await watch.close();
    });

    test('the route is fetched again when an end moves', () async {
      final maps = FakeMapsService();
      const a = GeoPoint(1, 1);
      const b = GeoPoint(2, 2);
      const c = GeoPoint(3, 3);
      final route = RideRouteCubit(rideId: 'b1', mapsService: maps);
      await route.load(a, b);
      final first = route.state;
      expect(first.fullRoute, isNotEmpty);
      await route.load(a, b);
      expect(route.state, first);
      await route.load(a, c);
      expect(route.state.fullRoute, [a, c]);
      // A moved pickup refetches too.
      await route.load(b, c);
      expect(route.state.fullRoute, [b, c]);
      await route.close();
    });
  });
}
