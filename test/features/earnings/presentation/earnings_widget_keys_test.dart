import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week.dart';
import 'package:driver_lux_enroute/features/earnings/domain/entities/earnings_week_details.dart';
import 'package:driver_lux_enroute/features/earnings/domain/use_cases/earnings_use_case.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/earnings_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/stale_earnings_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/screens/earnings_screen.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/widgets/earnings_banner.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_earnings_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  // The dashboard holds the stale flag.
  Widget earnings() => BlocProvider(
    create: (_) => getIt<StaleEarningsCubit>(),
    child: const EarningsScreen(),
  );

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
          EarningsWeek(weekString: 'w1', status: DriverPayoutStatus.paid),
        ],
        details: {
          'w2': EarningsWeekDetails(
            weekString: 'w2',
            totalDriverAmount: 600,
            rides: [
              Ride(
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
    await tester.pumpWidget(authApp(earnings()));
    await tester.pumpAndSettle();
    for (final key in [
      EarningsWidgetKeys.page,
      EarningsWidgetKeys.scrollView,
      EarningsWidgetKeys.filterButton,
      EarningsWidgetKeys.totalEarningsText,
      EarningsWidgetKeys.weekSummary,
      EarningsWidgetKeys.selectedWeekText,
      EarningsWidgetKeys.weekStatusBadge,
      EarningsWidgetKeys.latestTransactionsTitle,
      EarningsWidgetKeys.transactionCard(id),
      EarningsWidgetKeys.transactionAmountText(id),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Same top gap as History's tabs; no band under the list.
    final scrollView = tester.getRect(
      find.byKey(EarningsWidgetKeys.scrollView),
    );
    expect(
      scrollView.top - tester.getRect(find.byType(AppBar)).bottom,
      AppSpacing.md,
    );
    expect(
      scrollView.bottom,
      tester.getRect(find.byKey(EarningsWidgetKeys.page)).bottom,
    );
    expect(find.text(r'$600.00'), findsOneWidget);
    expect(find.text(r'$80.00'), findsOneWidget);
    // The ride's payout status, not its trip status.
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    // Yellow: readable on the black banner.
    final week = find.byKey(EarningsWidgetKeys.selectedWeekText);
    expect(
      tester.widget<Text>(week).style?.color,
      Theme.of(tester.element(week)).colorScheme.tertiary,
    );
    // The week sits in the banner.
    expect(
      find.descendant(
        of: find.byType(EarningsBanner),
        matching: find.byKey(EarningsWidgetKeys.weekSummary),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(EarningsWidgetKeys.weekStatusBadge),
        matching: find.text('Pending'),
      ),
      findsOneWidget,
    );

    // An older week: its rides, without the "Latest Transactions" title.
    // Filter sheet: a chip per week.
    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    for (final key in [
      EarningsWidgetKeys.filterSheet,
      EarningsWidgetKeys.weekList,
      EarningsWidgetKeys.weekChip('w2'),
      EarningsWidgetKeys.weekChip('w1'),
      EarningsWidgetKeys.applyFiltersButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Weeks are stacked full width, newest first.
    final w2 = tester.getRect(find.byKey(EarningsWidgetKeys.weekChip('w2')));
    final w1 = tester.getRect(find.byKey(EarningsWidgetKeys.weekChip('w1')));
    final list = tester.getRect(find.byKey(EarningsWidgetKeys.weekList));
    expect(w1.top, greaterThan(w2.bottom));
    expect(w2.left, list.left);
    expect(w2.right, list.right);
    expect(w1.width, w2.width);
    // Each week shows its own payout status.
    expect(find.text('w2 · Pending'), findsOneWidget);
    expect(find.text('w1 · Paid'), findsOneWidget);
    // Already on the latest week.
    expect(find.byKey(EarningsWidgetKeys.clearFiltersButton), findsNothing);
    // A picked week applies only with the button.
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

    // "Latest week": back to the latest week and its title.
    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EarningsWidgetKeys.clearFiltersButton));
    await tester.pumpAndSettle();
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsOneWidget,
    );
  });

  testWidgets('Banner grows with large text on a narrow screen', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    useRepository(
      FakeEarningsRepository(
        weeks: [
          EarningsWeek(
            weekString: 'Sep 28 2026 to Oct 04 2026',
            startsOn: DateTime(2026, 9, 28),
            endsOn: DateTime(2026, 10, 4),
            totalAmount: 63,
            status: DriverPayoutStatus.paid,
          ),
        ],
      ),
    );
    await tester.pumpWidget(authApp(earnings()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(EarningsBanner)).height,
      greaterThan(AppSizes.earningsBannerArtHeight),
    );
  });

  testWidgets('After a restart the sheet opens on the week on the banner', (
    tester,
  ) async {
    useRepository(
      FakeEarningsRepository(
        weeks: const [
          EarningsWeek(weekString: 'w2', status: DriverPayoutStatus.pending),
          EarningsWeek(weekString: 'w1', status: DriverPayoutStatus.paid),
        ],
      ),
    );
    await tester.pumpWidget(authApp(earnings()));
    await tester.pumpAndSettle();
    await tester
        .element(find.byKey(EarningsWidgetKeys.scrollView))
        .read<EarningsCubit>()
        .selectWeek('w1');
    await tester.pumpAndSettle();

    // A new cubit restores the cached weeks and the picked one.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(authApp(earnings()));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.weekStatusBadge), findsOneWidget);
    await tester.tap(find.byKey(EarningsWidgetKeys.filterButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AppChip>(
            find.descendant(
              of: find.byKey(EarningsWidgetKeys.weekChip('w1')),
              matching: find.byType(AppChip),
            ),
          )
          .selected,
      isTrue,
    );
  });

  testWidgets('No weeks: zero total and the empty state, one summary call', (
    tester,
  ) async {
    final repo = FakeEarningsRepository();
    useRepository(repo);
    await tester.pumpWidget(authApp(earnings()));
    await tester.pumpAndSettle();
    expect(find.byKey(EarningsWidgetKeys.emptyState), findsOneWidget);
    expect(
      find.byKey(EarningsWidgetKeys.latestTransactionsTitle),
      findsNothing,
    );
    expect(find.text(r'$0.00'), findsOneWidget);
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
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => earnings()),
            ),
            bottomNavigationBar: const SizedBox(height: AppSizes.buttonHeight),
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
        AppSizes.buttonHeight,
      );
    },
  );
}
