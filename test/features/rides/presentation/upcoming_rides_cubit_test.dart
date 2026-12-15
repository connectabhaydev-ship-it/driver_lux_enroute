import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_list/ride_list_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  final rides = [
    Ride(id: 'b1', pickup: 'A', scheduledAt: DateTime(2026, 12, 28, 17, 30)),
    const Ride(
      id: 'b2',
      pickup: 'B',
      dispatch: RideDispatch(driverStatus: DriverStatus.assigned),
    ),
  ];

  test('load fetches time=future once, then reads the cache', () async {
    final repo = FakeRidesRepository(rides: rides);
    final cubit = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.load();
    expect(repo.calls, ['list:future:0']);
    expect(cubit.state.rides, rides);
    await cubit.close();

    final restored = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    expect(restored.state.rides?.map((r) => r.id), ['b1', 'b2']);
    expect(restored.state.apiStatus, ApiStatus.initial);
    await restored.load();
    expect(repo.calls, ['list:future:0']);
  });

  test('upcoming puts an offer on top until it is accepted', () async {
    final repo = FakeRidesRepository(rides: rides);
    final cubit = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    final answers = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.load();
    expect(cubit.state.rides?.map((r) => r.id), ['b1', 'b2']);
    expect(cubit.state.upcoming.map((r) => r.id), ['b2', 'b1']);

    await answers.accept(rides[1]);
    cubit.applyAnswer(answers.state);
    expect(cubit.state.upcoming.map((r) => r.id), ['b1', 'b2']);
  });

  test('a ride under way stays loaded but leaves the Upcoming tab', () {
    const started = Ride(
      id: 'b3',
      status: BookingStatus.enRoute,
      dispatch: RideDispatch(driverStatus: DriverStatus.accept),
    );
    final state = RideListState(rides: [started, ...rides]);
    expect(state.upcoming.map((r) => r.id), ['b2', 'b1']);
    expect(state.underway, [started]);
  });

  test('a failed refresh keeps the shown rides and reports once', () async {
    final ok = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(FakeRidesRepository(rides: rides)),
      rideUpdates: fakeRideUpdates(),
    );
    await ok.load();
    await ok.close();
    final failing = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(
        FakeRidesRepository(error: const FetchDataException('offline')),
      ),
      rideUpdates: fakeRideUpdates(),
    );
    await failing.refresh();
    expect(failing.state.rides?.length, 2);
    expect(failing.state.errorMessage, 'offline');
  });

  test('cancel rejects an open offer and cancels an accepted ride', () async {
    final repo = FakeRidesRepository();
    final cubit = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.cancel(rides[0]);
    await cubit.cancel(rides[1]);
    expect(repo.calls, ['cancel:b1', 'reject:b2']);
    expect(cubit.state.apiStatus, ApiStatus.success);
    expect(cubit.state.ride?.id, 'b2');
    expect(cubit.state.action, DriverStatus.reject);
  });

  test('accept and reject send the answer for an open offer', () async {
    final repo = FakeRidesRepository();
    final cubit = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.accept(rides[1]);
    expect(cubit.state.action, DriverStatus.accept);
    expect(cubit.state.answeredRide?.isRequest, isFalse);
    await cubit.reject(rides[1]);
    expect(cubit.state.answeredRide, isNull);
    expect(repo.calls, ['accept:b2', 'reject:b2']);
  });

  test('a refused answer on an open offer removes the ride', () async {
    final updates = FakeRideUpdatesRepository();
    final published = <RideUpdate>[];
    final sub = updates.updates.listen(published.add);
    final cubit = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(
        FakeRidesRepository(error: const ConflictException('Already taken')),
      ),
      rideUpdates: fakeRideUpdates(updates),
    );
    await cubit.accept(rides[1]);
    expect(cubit.state.offerGone, isTrue);
    final removed = published.single as RideRemoved;
    expect(removed.rideId, 'b2');
    expect(removed.reason, RideRemovalReason.unavailable);
    await sub.cancel();
    await cubit.close();
  });

  test('a 409 offer code closes the offer with its reason and text', () async {
    for (final (code, reason) in [
      ('OFFER_TAKEN', RideRemovalReason.taken),
      ('OFFER_EXPIRED', RideRemovalReason.expired),
      ('OFFER_WITHDRAWN', RideRemovalReason.withdrawn),
    ]) {
      final updates = FakeRideUpdatesRepository();
      final published = <RideUpdate>[];
      final sub = updates.updates.listen(published.add);
      final cubit = RideAssignmentCubit(
        ridesUseCase: RidesUseCase(
          FakeRidesRepository(error: ConflictException('Too late', code)),
        ),
        rideUpdates: fakeRideUpdates(updates),
      );
      // Applies to accept and decline alike.
      await cubit.reject(rides[1]);
      final removed = published.single as RideRemoved;
      expect(removed.reason, reason);
      expect(removed.message, 'Too late');
      expect(cubit.state.gone, same(removed));
      await sub.cancel();
      await cubit.close();
    }
  });

  test('a network failure keeps the offer', () async {
    final updates = FakeRideUpdatesRepository();
    final published = <RideUpdate>[];
    final sub = updates.updates.listen(published.add);
    final cubit = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(
        FakeRidesRepository(error: const FetchDataException('Offline')),
      ),
      rideUpdates: fakeRideUpdates(updates),
    );
    await cubit.accept(rides[1]);
    expect(cubit.state.offerGone, isFalse);
    expect(cubit.state.apiStatus, ApiStatus.error);
    expect(published, isEmpty);
    await sub.cancel();
    await cubit.close();
  });

  test(
    'applyAnswer keeps an accepted offer and drops a rejected one',
    () async {
      final repo = FakeRidesRepository(rides: rides);
      final list = UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(repo),
        rideUpdates: fakeRideUpdates(),
      );
      final answers = RideAssignmentCubit(
        ridesUseCase: RidesUseCase(repo),
        rideUpdates: fakeRideUpdates(),
      );
      await list.load();
      expect(list.state.rides?.last.isRequest, isTrue);

      await answers.accept(rides[1]);
      list.applyAnswer(answers.state);
      expect(list.state.rides?.map((r) => r.isRequest), [false, false]);

      await answers.reject(rides[1]);
      list.applyAnswer(answers.state);
      expect(list.state.rides?.map((r) => r.id), ['b1']);
      expect(repo.calls.where((c) => c.startsWith('list')), ['list:future:0']);
    },
  );

  test('remove drops a cancelled ride without a refetch', () async {
    final repo = FakeRidesRepository(rides: rides);
    final cubit = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.load();
    cubit.remove('b1');
    expect(cubit.state.rides?.map((r) => r.id), ['b2']);
    expect(repo.calls, ['list:future:0']);
  });

  test('loadMore appends the next page until all are loaded', () async {
    final all = [
      for (var i = 0; i < AppConstants.defaultPageSize + 5; i++)
        Ride(id: 'r$i'),
    ];
    final repo = FakeRidesRepository(rides: all);
    final cubit = UpcomingRidesCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    await cubit.load();
    expect(cubit.state.rides?.length, AppConstants.defaultPageSize);
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.state.rides?.length, all.length);
    expect(cubit.state.hasMore, isFalse);
    await cubit.loadMore();
    expect(repo.calls, [
      'list:future:0',
      'list:future:${AppConstants.defaultPageSize}',
    ]);

    // Only the first page is cached.
    final json = cubit.toJson(cubit.state)!;
    expect((json['rides'] as List).length, AppConstants.defaultPageSize);
    expect(json['totalCount'], all.length);
  });
}
