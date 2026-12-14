import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_assignment_result.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/cancel_ride_link.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_ride_updates_repository.dart';
import '../../../support/fake_rides_repository.dart';

/// Holds the answer back until [answer] completes.
class _SlowRidesRepository extends FakeRidesRepository {
  final answer = Completer<Either<Exception, RideAssignmentResult>>();

  @override
  Future<Either<Exception, RideAssignmentResult>> updateAssignment({
    required String rideId,
    required DriverStatus status,
  }) => answer.future;
}

void main() {
  testWidgets('shows a spinner in the same space while cancelling', (
    tester,
  ) async {
    final repo = _SlowRidesRepository();
    final cubit = RideAssignmentCubit(
      ridesUseCase: RidesUseCase(repo),
      rideUpdates: fakeRideUpdates(),
    );
    addTearDown(cubit.close);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: Column(
              children: [
                CancelRideLink(
                  linkKey: RidesWidgetKeys.detailsCancelRideButton,
                  label: 'Cancel Ride',
                  onTap: () => taps++,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final link = find.byKey(RidesWidgetKeys.detailsCancelRideButton);
    final size = tester.getSize(find.byType(CancelRideLink));
    expect(find.byType(AppLoadingIndicator), findsNothing);
    await tester.tap(link);
    await tester.pump(AppMotion.slower);
    expect(taps, 1);

    unawaited(cubit.cancel(const Ride(id: 'b1')));
    await tester.pump();
    await tester.pump();
    expect(find.byType(AppLoadingIndicator), findsOneWidget);
    expect(tester.getSize(find.byType(CancelRideLink)), size);
    await tester.tap(link, warnIfMissed: false);
    await tester.pump(AppMotion.slower);
    expect(taps, 1, reason: 'no second cancel while one is sent');

    repo.answer.complete(const Right(RideAssignmentResult(message: '')));
    await tester.pump();
    await tester.pump();
    expect(find.byType(AppLoadingIndicator), findsNothing);
  });
}
