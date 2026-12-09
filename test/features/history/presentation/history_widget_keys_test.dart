import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/history_rides_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/screens/history_screen.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_fare.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_rides_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void useRepository(FakeRidesRepository repo) => getIt
    ..unregister<HistoryRidesCubit>()
    ..registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
      (tab, _) => HistoryRidesCubit(tab: tab, ridesUseCase: RidesUseCase(repo)),
    );

  const id = 'b1';
  final ride = Ride(
    id: id,
    pickup: 'Pickup',
    dropOff: 'Drop-off',
    scheduledAt: DateTime(2024, 5, 28, 17, 30),
    status: BookingStatus.completed,
    fare: const RideFare(estimatedAmount: 80),
  );

  testWidgets('HistoryWidgetKeys are wired', (tester) async {
    final repo = FakeRidesRepository(rides: [ride]);
    useRepository(repo);
    await tester.pumpWidget(authApp(const HistoryScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      HistoryWidgetKeys.page,
      HistoryWidgetKeys.tabsSegmented,
      HistoryWidgetKeys.scrollView(TripHistoryTab.ongoing.name),
      HistoryWidgetKeys.rideCard(id),
      HistoryWidgetKeys.amountText(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Design: no status line on Ongoing.
    expect(find.byKey(HistoryWidgetKeys.statusLabel(id)), findsNothing);

    await tester.tap(find.byKey(CommonWidgetKeys.segment('completed')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HistoryWidgetKeys.scrollView(TripHistoryTab.completed.name)),
      findsOneWidget,
    );
    expect(find.byKey(HistoryWidgetKeys.statusLabel(id)), findsOneWidget);
    // Each tab fetches its own filter once.
    expect(repo.calls, ['list:present:0', 'list:completed:0']);

    // Back to Ongoing: kept alive, no refetch.
    await tester.tap(find.byKey(CommonWidgetKeys.segment('ongoing')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['list:present:0', 'list:completed:0']);
  });

  testWidgets('an empty tab shows its empty state', (tester) async {
    useRepository(FakeRidesRepository());
    await tester.pumpWidget(authApp(const HistoryScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.segment('cancelled')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HistoryWidgetKeys.emptyState(TripHistoryTab.cancelled.name)),
      findsOneWidget,
    );
  });
}
