import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_ride.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week_details.dart';
import 'package:driver_lux_enroute/features/earnings/domain/use_cases/earnings_use_case.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/earnings_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/screens/earnings_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_earnings_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void useRepository(FakeEarningsRepository repo) => getIt
    ..unregister<EarningsCubit>()
    ..registerFactory(
      () => EarningsCubit(earningsUseCase: EarningsUseCase(repo)),
    );

  testWidgets('EarningsWidgetKeys are wired', (tester) async {
    const id = 'b1';
    useRepository(
      FakeEarningsRepository(
        weeks: const [
          EarningsWeek(weekString: 'w2', status: DriverPayoutStatus.pending),
          EarningsWeek(weekString: 'w1'),
        ],
        details: {
          'w2': EarningsWeekDetails(
            weekString: 'w2',
            totalDriverAmount: 600,
            rides: [
              EarningsRide(
                id: id,
                status: BookingStatus.completed,
                pickup: 'Pickup',
                dropOff: 'Drop-off',
                scheduledAt: DateTime(2024, 5, 28, 17, 30),
                driverAmount: 80,
                driverPaymentStatus: DriverPayoutStatus.paid,
              ),
            ],
          ),
        },
      ),
    );
    await tester.pumpWidget(authApp(const EarningsScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      EarningsWidgetKeys.page,
      EarningsWidgetKeys.scrollView,
      EarningsWidgetKeys.filterButton,
      EarningsWidgetKeys.totalEarningsText,
      EarningsWidgetKeys.weekSummary,
      EarningsWidgetKeys.selectedWeekText,
      EarningsWidgetKeys.selectedFilterText,
      EarningsWidgetKeys.weekStatusBadge,
      EarningsWidgetKeys.latestTransactionsTitle,
      EarningsWidgetKeys.transactionCard(id),
      EarningsWidgetKeys.transactionAmountText(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text(r'$600'), findsOneWidget);
    expect(find.text(r'$80'), findsOneWidget);
    // The ride's payout status, not its trip status.
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('Filter: All'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(EarningsWidgetKeys.weekStatusBadge),
        matching: find.text('Pending'),
      ),
      findsOneWidget,
    );

    // An older week: its rides, without the "Latest Transactions" title.
    // Filter sheet: status options and a chip per week.
    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    for (final key in [
      EarningsWidgetKeys.filterSheet,
      EarningsWidgetKeys.statusSegmented,
      CommonWidgetKeys.segment('all'),
      CommonWidgetKeys.segment('pending'),
      CommonWidgetKeys.segment('paid'),
      EarningsWidgetKeys.weekList,
      EarningsWidgetKeys.weekChip('w2'),
      EarningsWidgetKeys.weekChip('w1'),
      EarningsWidgetKeys.applyFiltersButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Two short weeks fit: side by side, sharing the row's full width.
    final w2 = tester.getRect(find.byKey(EarningsWidgetKeys.weekChip('w2')));
    final w1 = tester.getRect(find.byKey(EarningsWidgetKeys.weekChip('w1')));
    final row = tester.getRect(find.byKey(EarningsWidgetKeys.weekList));
    expect(w1.top, w2.top);
    expect(w1.left, greaterThan(w2.right));
    expect(w1.width, w2.width);
    expect(w2.left, row.left);
    expect(w1.right, row.right);
    // Default filters: nothing to clear.
    expect(find.byKey(EarningsWidgetKeys.clearFiltersButton), findsNothing);
    // A picked week applies only with Apply.
    await tester.tap(find.byKey(EarningsWidgetKeys.weekChip('w1')));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.filterSheet), findsOneWidget);
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(EarningsWidgetKeys.applyFiltersButton),
    );
    await tester.tap(find.byKey(EarningsWidgetKeys.applyFiltersButton));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.filterSheet), findsNothing);
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsNothing,
    );
    expect(find.byKey(EarningsWidgetKeys.emptyState), findsOneWidget);

    // Clear filters: back to the latest week and its title.
    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EarningsWidgetKeys.clearFiltersButton));
    await tester.pumpAndSettle();
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsOneWidget,
    );
  });

  testWidgets('No weeks: zero total and the empty state, one summary call', (
    tester,
  ) async {
    final repo = FakeEarningsRepository();
    useRepository(repo);
    await tester.pumpWidget(authApp(const EarningsScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.emptyState), findsOneWidget);
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsNothing,
    );
    expect(find.text(r'$0'), findsOneWidget);
    expect(repo.calls, ['summary']);

    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.noWeeksText), findsOneWidget);
  });

  testWidgets(
    'Filter sheet opens above the tab navigator (covers the nav bar)',
    (tester) async {
      useRepository(
        FakeEarningsRepository(weeks: const [EarningsWeek(weekString: 'w1')]),
      );
      // Like the dashboard: the tab has its own navigator under the shell's
      // bottom bar.
      await tester.pumpWidget(
        authApp(
          Scaffold(
            extendBody: true,
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const EarningsScreen(),
              ),
            ),
            bottomNavigationBar: const SizedBox(
              height: AppSizes.buttonHeightLg,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
      await tester.pumpAndSettle();

      final sheet = tester.element(find.byKey(EarningsWidgetKeys.filterSheet));
      final root = tester.state<NavigatorState>(find.byType(Navigator).first);
      expect(Navigator.of(sheet), root);
      expect(
        tester
            .getSize(find.byKey(EarningsWidgetKeys.applyFiltersButton))
            .height,
        AppSizes.buttonHeightLg,
      );
    },
  );
}
