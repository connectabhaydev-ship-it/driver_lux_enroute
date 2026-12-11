import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/earnings/data/models/earnings_week_model.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week_details.dart';
import 'package:driver_lux_enroute/features/earnings/domain/use_cases/earnings_use_case.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/earnings_cubit.dart';
import 'package:driver_lux_enroute/features/rides/data/models/ride_model.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_earnings_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  FakeEarningsRepository repo() => FakeEarningsRepository(
    weeks: const [
      EarningsWeek(
        weekString: 'w2',
        totalAmount: 600,
        status: DriverPayoutStatus.pending,
      ),
      EarningsWeek(weekString: 'w1', status: DriverPayoutStatus.paid),
    ],
    details: {
      'w2': EarningsWeekDetails(
        weekString: 'w2',
        totalDriverAmount: 600,
        rides: [
          Ride(
            id: 'b1',
            status: BookingStatus.completed,
            pickup: 'A',
            scheduledAt: DateTime.fromMillisecondsSinceEpoch(1716917400000),
            driverAmount: 80,
          ),
        ],
      ),
    },
  );

  test('load opens the first (latest) week, then caches it', () async {
    final r = repo();
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    expect(r.calls, ['summary', 'details:w2']);
    expect(cubit.state.overview?.total, 600);
    expect(cubit.state.overview?.shown?.rides.single.id, 'b1');

    // Cached data restores as-is and a second load doesn't call the API.
    final json = cubit.toJson(cubit.state)!;
    final restored = cubit.fromJson(json);
    expect(restored?.overview?.total, 600);
    expect(cubit.toJson(restored!), json);
    await cubit.load();
    expect(r.calls, ['summary', 'details:w2']);
    await cubit.close();
  });

  test('weeks: fetched once each, refresh keeps the selected week', () async {
    final r = repo();
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    await cubit.selectWeek('w1');
    expect(cubit.state.overview?.selectedWeek, 'w1');
    await cubit.selectWeek('w2');
    await cubit.selectWeek('w1');
    expect(r.calls, ['summary', 'details:w2', 'details:w1']);

    await cubit.refresh();
    expect(cubit.state.overview?.selectedWeek, 'w1');
    expect(r.calls.last, 'details:w1');
    await cubit.close();
  });

  test('refresh on the latest week moves to a newer one', () async {
    final weeks = [const EarningsWeek(weekString: 'w1')];
    final r = FakeEarningsRepository(weeks: weeks);
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    weeks.insert(0, const EarningsWeek(weekString: 'w2'));
    await cubit.refresh();
    expect(cubit.state.overview?.selectedWeek, 'w2');
    await cubit.close();
  });

  test('latest week: back to it without a new call', () async {
    final r = repo();
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    await cubit.selectWeek('w1');
    await cubit.showLatestWeek();
    expect(cubit.state.overview?.selectedWeek, 'w2');
    expect(r.calls, ['summary', 'details:w2', 'details:w1']);
    await cubit.close();
  });

  test('a week picked during a refresh is kept and loaded', () async {
    final r = repo();
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    final refreshing = cubit.refresh();
    await cubit.selectWeek('w1');
    expect(cubit.state.overview?.selectedWeek, 'w1');
    await refreshing;
    expect(cubit.state.overview?.selectedWeek, 'w1');
    expect(cubit.state.overview?.shown, isNotNull);
    expect(r.calls.last, 'details:w1');
    await cubit.close();
  });

  test('a week that fails to load goes back to the previous one', () async {
    final r = repo()..failing.add('w1');
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(r));
    await cubit.load();
    await cubit.selectWeek('w1');
    expect(cubit.state.overview?.selectedWeek, 'w2');
    expect(cubit.state.errorMessage, isNotNull);
    expect(r.calls, ['summary', 'details:w2', 'details:w1']);
    await cubit.close();
  });

  test('bad cached data starts fresh', () async {
    final cubit = EarningsCubit(earningsUseCase: EarningsUseCase(repo()));
    expect(cubit.fromJson({'overview': 'x'}), isNull);
    await cubit.close();
  });

  test('models skip items without an id and read booking keys', () {
    expect(
      EarningsWeekModel.listFromJson([
        {'status': 'paid'},
      ]),
      isEmpty,
    );
    final ride = RideModel.fromJson({
      '_id': 'b9',
      'status': 'completed',
      'sourceName': 'JFK',
      'destName': '24W',
      'scheduledEpoch': 1716917400,
      'driverAmount': 80,
    });
    expect(ride?.id, 'b9');
    expect(ride?.driverAmount, 80);
    expect(ride?.status?.tripStatus, TripStatus.completed);
    expect(RideModel.fromJson({'sourceName': 'JFK'}), isNull);
  });
}
