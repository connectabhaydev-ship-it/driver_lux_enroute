import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/history_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_rides_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  HistoryRidesCubit cubit(TripHistoryTab tab, FakeRidesRepository repo) =>
      HistoryRidesCubit(tab: tab, ridesUseCase: RidesUseCase(repo));

  test('each tab asks for its own time / status filter', () async {
    final repo = FakeRidesRepository(rides: const [Ride(id: 'b1')]);
    for (final tab in TripHistoryTab.values) {
      await cubit(tab, repo).load();
    }
    expect(repo.calls, [
      'list:present:0',
      'list:completed:0',
      'list:cancelled:0',
    ]);
  });

  test('each tab caches separately', () async {
    final repo = FakeRidesRepository(rides: const [Ride(id: 'b1')]);
    final completed = cubit(TripHistoryTab.completed, repo);
    await completed.load();
    await completed.close();

    expect(cubit(TripHistoryTab.completed, repo).state.rides?.length, 1);
    expect(cubit(TripHistoryTab.cancelled, repo).state.rides, isNull);
  });
}
