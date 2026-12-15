import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/widgets/ride_route_map.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/in_memory_hydrated_storage.dart';

const _pickup = GeoPoint(30.01, 76);
const _bend = GeoPoint(30.02, 76.05);
const _dropOff = GeoPoint(30.03, 76);

/// Routes with a bend (never a straight line); counts the calls.
class _CountingMaps extends FakeMapsService {
  int calls = 0;

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls++;
    return DrivingRoute(points: [from, _bend, to]);
  }
}

Ride _ride(
  BookingStatus status, {
  DriverStatus driverStatus = DriverStatus.accept,
  GeoPoint dropOff = _dropOff,
}) => Ride(
  id: 'b1',
  status: status,
  pickupLocation: _pickup,
  dropOffLocation: dropOff,
  dispatch: RideDispatch(driverStatus: driverStatus),
);

void main() {
  late _CountingMaps maps;

  setUp(() {
    HydratedBloc.storage = InMemoryHydratedStorage();
    maps = _CountingMaps();
    if (getIt.isRegistered<RideRouteCubit>()) {
      getIt.unregister<RideRouteCubit>();
    }
    getIt.registerFactoryParam<RideRouteCubit, String, void>(
      (id, _) => RideRouteCubit(rideId: id, mapsService: maps),
    );
  });

  tearDown(() => getIt.unregister<RideRouteCubit>());

  /// Opens the map of [ride] and returns the line it draws.
  Future<List<GeoPoint>> line(WidgetTester tester, Ride ride) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      authApp(
        Scaffold(
          body: RideRouteScope(
            ride: ride,
            child: RideRouteMap(ride: ride),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<AppMap>(find.byType(AppMap)).route;
  }

  testWidgets('a finished ride without a cached route draws a straight line '
      'and never calls the route API', (tester) async {
    for (final ride in [
      _ride(BookingStatus.completed),
      _ride(BookingStatus.cancelled),
      _ride(BookingStatus.cancelled, driverStatus: DriverStatus.assigned),
      _ride(BookingStatus.scheduled, driverStatus: DriverStatus.reject),
      _ride(BookingStatus.scheduled, driverStatus: DriverStatus.cancel),
    ]) {
      expect(await line(tester, ride), [_pickup, _dropOff]);
    }
    expect(maps.calls, 0);
  });

  testWidgets('an upcoming ride fetches its route once; finished, it shows '
      'the cached one', (tester) async {
    const route = [_pickup, _bend, _dropOff];
    expect(await line(tester, _ride(BookingStatus.scheduled)), route);
    expect(await line(tester, _ride(BookingStatus.completed)), route);
    expect(await line(tester, _ride(BookingStatus.cancelled)), route);
    expect(maps.calls, 1);
  });

  testWidgets('a route cached for another drop-off is not shown', (
    tester,
  ) async {
    const moved = GeoPoint(30.05, 76);
    await line(tester, _ride(BookingStatus.scheduled));
    expect(await line(tester, _ride(BookingStatus.completed, dropOff: moved)), [
      _pickup,
      moved,
    ]);
    expect(maps.calls, 1);
  });

  test('a cached route starting at the car is joined to the pickup', () {
    final state = RideRouteState(
      toDropOff: RouteProgress.start(const [_bend, _dropOff], to: _dropOff),
    );
    expect(state.finishedRoute(_pickup, _dropOff), [_pickup, _bend, _dropOff]);
    expect(state.finishedRoute(null, _dropOff), isEmpty);
  });
}
