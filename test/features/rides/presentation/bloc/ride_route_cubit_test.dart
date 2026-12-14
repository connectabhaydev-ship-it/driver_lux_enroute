import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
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

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls.add((from, to));
    if (fails) throw Exception('route');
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
  late DateTime now;
  late RideRouteCubit cubit;

  setUp(() {
    storage = _CountingStorage();
    HydratedBloc.storage = storage;
    maps = _CountingMaps();
    now = DateTime(2026, 12, 10, 9);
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

  test('off route: reroutes once, then waits for the cooldown', () async {
    await cubit.track(_ride(BookingStatus.onTrip));
    await cubit.progress(_pickup);
    const away = GeoPoint(30.02, 76.01);
    for (var i = 0; i < TrackingConstants.offRouteFixes; i++) {
      await cubit.progress(away);
    }
    expect(maps.calls.last, (away, _dropOff));
    expect(maps.calls, hasLength(2));

    const further = GeoPoint(30.02, 76.02);
    for (var i = 0; i < TrackingConstants.offRouteFixes + 1; i++) {
      await cubit.progress(further);
    }
    expect(maps.calls, hasLength(2));

    now = now.add(TrackingConstants.rerouteCooldown);
    await cubit.progress(further);
    expect(maps.calls, hasLength(3));
  });

  test('at most maxReroutesPerLeg reroutes per leg', () async {
    await cubit.track(_ride(BookingStatus.onTrip));
    await cubit.progress(_pickup);
    for (var r = 0; r < TrackingConstants.maxReroutesPerLeg + 2; r++) {
      final away = GeoPoint(30.02, 76.01 + r * 0.01);
      for (var i = 0; i < TrackingConstants.offRouteFixes; i++) {
        await cubit.progress(away);
      }
      now = now.add(TrackingConstants.rerouteCooldown);
    }
    expect(maps.calls, hasLength(1 + TrackingConstants.maxReroutesPerLeg));
  });

  test('a stale driver → pickup route is fetched again on the first '
      'live fix off it', () async {
    await cubit.track(_ride(BookingStatus.enRoute));
    await cubit.progress(_driver);
    await cubit.close();

    // Reopened later, far from where the cached route starts.
    cubit = RideRouteCubit(rideId: 'b1', mapsService: maps, clock: () => now);
    await cubit.track(_ride(BookingStatus.enRoute));
    const elsewhere = GeoPoint(29.99, 76.01);
    await cubit.progress(elsewhere);
    expect(maps.calls.last, (elsewhere, _pickup));
    expect(cubit.state.remaining.first, elsewhere);

    // Confirmed: later off-route fixes wait for the usual rules.
    await cubit.progress(elsewhere);
    final calls = maps.calls.length;
    await cubit.progress(const GeoPoint(29.98, 76.03));
    expect(maps.calls, hasLength(calls));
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
