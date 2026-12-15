import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:driver_lux_enroute/core/utils/geo_utils.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_route/ride_route_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/in_memory_hydrated_storage.dart';

/// Counts the writes.
class _CountingStorage extends InMemoryHydratedStorage {
  int writes = 0;

  @override
  Future<void> write(String key, dynamic value) {
    writes++;
    return super.write(key, value);
  }
}

const _pickup = GeoPoint(30.01, 76);
const _dropOff = GeoPoint(30.03, 76);
const _driver = GeoPoint(30, 76);

/// Straight routes of 11 points; counts the calls.
class _CountingMaps implements BaseMapsService {
  final List<(GeoPoint, GeoPoint)> calls = [];
  bool fails = false;
  bool offline = false;
  bool empty = false;

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls.add((from, to));
    if (offline) throw const NoConnectionException();
    if (fails) throw Exception('route');
    if (empty) return DrivingRoute.none;
    return DrivingRoute(
      points: [for (var i = 0; i <= 10; i++) GeoUtils.lerp(from, to, i / 10)],
      distanceMeters: DistanceUnit.metersPerMile * 2,
      durationSeconds: 600,
    );
  }

  @override
  Future<PlaceAddress?> addressAt(GeoPoint point) async => null;

  @override
  Future<List<PlaceSuggestion>> search(String q, {GeoPoint? near}) async =>
      const [];

  @override
  Future<PlaceAddress?> place(String placeId) async => null;
}

Ride _ride(
  BookingStatus status, {
  BookingType type = BookingType.pointToPoint,
}) => Ride(
  id: 'b1',
  type: type,
  status: status,
  pickupLocation: _pickup,
  dropOffLocation: _dropOff,
  dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
);

void main() {
  late _CountingStorage storage;
  late _CountingMaps maps;
  late RideRouteCubit cubit;
  late DateTime now;

  setUp(() {
    storage = _CountingStorage();
    HydratedBloc.storage = storage;
    maps = _CountingMaps();
    now = DateTime(2026, 12, 15, 9);
    cubit = RideRouteCubit(rideId: 'b1', mapsService: maps, clock: () => now);
  });

  tearDown(() => cubit.close());

  test('the leg follows the ride status', () {
    expect(TripStatus.accepted.routeLeg(hourly: false), RouteLeg.toPickup);
    expect(TripStatus.enRoute.routeLeg(hourly: true), RouteLeg.toPickup);
    expect(TripStatus.arrived.routeLeg(hourly: false), RouteLeg.toDropOff);
    expect(TripStatus.onTrip.routeLeg(hourly: true), isNull);
    expect(TripStatus.request.routeLeg(hourly: false), isNull);
    expect(TripStatus.completed.routeLeg(hourly: false), isNull);
  });

  test('to the pickup: one call, then the route shrinks locally', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    expect(maps.calls, [(_pickup, _dropOff)], reason: 'no driver fix yet');
    await cubit.progress(_driver);
    expect(cubit.state.leg, RouteLeg.toPickup);
    expect(cubit.state.remaining, hasLength(11));

    for (final lat in [30.002, 30.004, 30.006]) {
      await cubit.progress(GeoPoint(lat, 76));
    }
    expect(maps.calls, [(_pickup, _dropOff), (_driver, _pickup)]);
    expect(cubit.state.remaining.first.latitude, closeTo(30.006, 1e-9));
    expect(cubit.state.remaining.last, _pickup);
  });

  test('before the pickup the line runs driver → pickup → drop-off', () async {
    await cubit.track(_ride(BookingStatus.scheduled));
    await cubit.progress(_driver);
    final line = RideRouteState.joined(cubit.state.ahead);
    expect(line, hasLength(22));
    expect(line.first, _driver);
    expect(line.last, _dropOff);
  });

  test('pickup → drop-off from arrived, fetched once', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    await cubit.track(_ride(BookingStatus.arrived));
    await cubit.progress(_pickup);
    await cubit.track(_ride(BookingStatus.onTrip));
    await cubit.progress(const GeoPoint(30.015, 76));
    expect(maps.calls, hasLength(2));
    expect(cubit.state.leg, RouteLeg.toDropOff);
    expect(cubit.state.ahead.$2, isEmpty);
    expect(cubit.state.remaining.first.latitude, closeTo(30.015, 1e-9));
  });

  test('hourly: driver → pickup only, no route after the pickup', () async {
    await cubit.track(_ride(BookingStatus.enRoute, type: BookingType.hourly));
    await cubit.progress(_driver);
    expect(maps.calls, [(_driver, _pickup)]);
    expect(RideRouteState.joined(cubit.state.ahead).last, _pickup);

    await cubit.track(_ride(BookingStatus.onTrip, type: BookingType.hourly));
    await cubit.progress(_pickup);
    expect(cubit.state.leg, isNull);
    expect(cubit.state.remaining, isEmpty);
    expect(maps.calls, hasLength(1));
  });

  test('pickup → drop-off keeps its time and distance (one call)', () async {
    expect(cubit.state.rideEstimate, DrivingRoute.none);
    await cubit.load(_pickup, _dropOff);
    expect(maps.calls, hasLength(1));
    expect(cubit.state.rideEstimate.minutes, 10);
    expect(cubit.state.rideEstimate.miles, closeTo(2, 1e-9));
  });

  test('a failed route leaves no estimate', () async {
    maps.fails = true;
    await cubit.load(_pickup, _dropOff);
    expect(cubit.state.rideEstimate, DrivingRoute.none);
  });

  test('ride details reuse the cached pickup → drop-off route', () async {
    await cubit.load(_pickup, _dropOff);
    await cubit.track(_ride(BookingStatus.onTrip));
    await cubit.progress(_pickup);
    expect(maps.calls, hasLength(1));
    expect(cubit.state.fullRoute, hasLength(11));
  });

  test('off the route the drawn line stays: no new call', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    expect(maps.calls, hasLength(2));
    final line = cubit.state.ahead;
    for (var i = 1; i <= 20; i++) {
      await cubit.progress(GeoPoint(30.005, 76 + i * 0.01));
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.ahead, line);

    // Back on it further along: the travelled part is cut off again.
    await cubit.progress(const GeoPoint(30.006, 76));
    expect(cubit.state.remaining.first.latitude, closeTo(30.006, 1e-9));

    await cubit.track(_ride(BookingStatus.onTrip));
    for (var i = 1; i <= 20; i++) {
      await cubit.progress(GeoPoint(30.02, 76 + i * 0.01));
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.remaining, hasLength(11));
  });

  test('pickup reached by another road: only the ride is left', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    await cubit.progress(const GeoPoint(30.005, 76.01));
    expect(cubit.state.remaining, hasLength(11));

    // About 77 m beside the pickup: off the line, but there.
    await cubit.progress(const GeoPoint(30.01, 76.0008));
    expect(cubit.state.remaining, isEmpty);
    final line = RideRouteState.joined(cubit.state.ahead);
    expect((line.first, line.last), (_pickup, _dropOff));
    expect(maps.calls, hasLength(2));
  });

  test('reopened off the cached driver → pickup route: no new call', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    await cubit.close();

    cubit = RideRouteCubit(rideId: 'b1', mapsService: maps);
    await cubit.track(_ride(BookingStatus.enRoute));
    for (var i = 1; i <= 5; i++) {
      await cubit.progress(GeoPoint(29.99, 76 + i * 0.01));
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.remaining.first, _driver);
  });

  for (final (name, fail) in [
    ('failed call', (_CountingMaps m) => m.fails = true),
    ('call without a route', (_CountingMaps m) => m.empty = true),
  ]) {
    test('a $name is retried 3 times at most, 60 s apart', () async {
      fail(maps);
      await cubit.track(_ride(BookingStatus.onTrip));
      for (var i = 0; i < 10; i++) {
        await cubit.progress(_pickup);
      }
      expect(maps.calls, hasLength(1), reason: 'waits before a retry');
      for (var i = 0; i < 10; i++) {
        now = now.add(TrackingConstants.routeRetryDelay);
        await cubit.progress(_pickup);
        await cubit.progress(_pickup);
      }
      expect(maps.calls, hasLength(1 + TrackingConstants.maxRouteRetries));

      // A moved drop-off is a new line with its own retries.
      await cubit.load(_pickup, const GeoPoint(30.05, 76));
      expect(maps.calls, hasLength(2 + TrackingConstants.maxRouteRetries));
    });
  }

  test('a retry that works draws the line, then no more calls', () async {
    maps.fails = true;
    await cubit.track(_ride(BookingStatus.onTrip));
    maps.fails = false;
    now = now.add(TrackingConstants.routeRetryDelay);
    for (var i = 0; i < 5; i++) {
      await cubit.progress(_pickup);
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.remaining, hasLength(11));
  });

  test('offline uses up no retries: the line loads once back', () async {
    maps.offline = true;
    await cubit.track(_ride(BookingStatus.onTrip));
    for (var i = 0; i < 10; i++) {
      await cubit.progress(_pickup);
    }
    expect(cubit.state.remaining, isEmpty);
    maps.offline = false;
    await cubit.progress(_pickup);
    expect(cubit.state.remaining, hasLength(11));
  });

  test('a moved drop-off still fetches its new route', () async {
    await cubit.load(_pickup, _dropOff);
    const moved = GeoPoint(30.05, 76);
    await cubit.load(_pickup, moved);
    expect(maps.calls, [(_pickup, _dropOff), (_pickup, moved)]);
    expect(cubit.state.fullRoute.last, moved);
  });

  test('progress alone is not written to the cache', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    final writes = storage.writes;
    await cubit.progress(const GeoPoint(30.004, 76));
    expect(cubit.state.remaining, hasLength(7));
    expect(storage.writes, writes);

    final restored = RideRouteCubit(rideId: 'b1', mapsService: maps);
    addTearDown(restored.close);
    await cubit.close();
    expect(restored.state.toPickup?.points, hasLength(11));
  });
}
