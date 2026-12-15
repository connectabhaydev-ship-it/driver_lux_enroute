import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/maps_service/maps_service.dart';
import '../../../domain/entities/ride.dart';

part 'ride_route_state.dart';

/// A ride's driving routes, cached per ride ([id]) and fetched once per
/// leg: pickup → drop-off ([load]: Ride Details) and, on Active Ride
/// ([track] / [progress]), the driver's way to the pickup. As the car
/// moves the travelled part is cut off locally, and the whole way to the
/// pickup once the driver reaches it, also by another road. A drawn route is never
/// fetched again, also when the car leaves it (each call is billed); only a
/// new leg or a moved pickup / drop-off calls the route API. A failed call
/// is retried [TrackingConstants.maxRouteRetries] times at most,
/// [TrackingConstants.routeRetryDelay] apart.
class RideRouteCubit extends HydratedCubit<RideRouteState> {
  RideRouteCubit({
    required this.rideId,
    required BaseMapsService mapsService,
    DateTime Function()? clock,
  }) : _maps = mapsService,
       _now = clock ?? DateTime.now,
       super(const RideRouteState());

  final String rideId;
  final BaseMapsService _maps;
  final DateTime Function() _now;

  static const _tag = 'RideRoute';

  /// The end each leg is being fetched for (one request per leg and end).
  final Map<RouteLeg, GeoPoint> _fetching = {};

  /// Failed calls in a row per leg, for its ends (`from`: a fixed start
  /// only), and when the last one failed.
  final Map<RouteLeg, ({GeoPoint to, GeoPoint? from, int count, DateTime at})>
  _failures = {};

  /// The ride and the driver's last accepted position, for [progress].
  Ride? _ride;
  GeoPoint? _driverAt;

  /// The routes last written to the cache: progress alone is not stored,
  /// so a moving car doesn't rewrite the route every fix.
  (List<GeoPoint>?, List<GeoPoint>?) _saved = (null, null);

  @override
  String get id => rideId;

  /// Fetches pickup → drop-off unless it is cached for those ends; a
  /// failure keeps the pins only.
  Future<void> load(GeoPoint? pickup, GeoPoint? dropOff) =>
      _fetch(RouteLeg.toDropOff, pickup, dropOff, fixedStart: true);

  /// A finished ride ([Ride.isOver]): never calls the route API. Keeps the
  /// cached pickup → drop-off route, unless it was fetched for other ends.
  void restore(GeoPoint? pickup, GeoPoint? dropOff) {
    final cached = state.toDropOff;
    if (cached == null || dropOff == null) return;
    if (cached.fetchedFor(dropOff, from: pickup)) return;
    emit(state.withLeg(RouteLeg.toDropOff, null));
  }

  /// Active Ride, on each ride change: picks the leg for the ride's status
  /// and fetches its route if it isn't cached. Before the pickup the ride
  /// itself (pickup → drop-off) is fetched too, so the map shows the whole
  /// ride ([RideRouteState.ahead]); hourly rides have no drop-off leg.
  Future<void> track(Ride ride) {
    _ride = ride;
    return _track();
  }

  /// Active Ride, on each accepted fix of the driver's own location
  /// ([driverAt]): cuts off what the car has travelled, and fetches the
  /// first route of a leg that starts at the driver.
  Future<void> progress(GeoPoint driverAt) {
    _driverAt = driverAt;
    return _track();
  }

  Future<void> _track() async {
    final ride = _ride;
    if (ride == null) return;
    final hourly = ride.type?.isHourly ?? false;
    final leg = ride.tripStatus?.routeLeg(hourly: hourly);
    if (leg != state.leg) emit(state.showing(leg));
    if (leg == null) return;
    await Future.wait([
      _trackLeg(leg, ride),
      if (leg.startsAtDriver && !hourly)
        load(ride.pickupLocation, ride.dropOffLocation),
    ]);
  }

  Future<void> _trackLeg(RouteLeg leg, Ride ride) async {
    final driverAt = _driverAt;
    final to = leg.startsAtDriver ? ride.pickupLocation : ride.dropOffLocation;
    final from = leg.startsAtDriver ? null : ride.pickupLocation;
    final route = state.of(leg);
    if (to == null) return;
    if (route == null || !route.fetchedFor(to, from: from)) {
      return _fetch(leg, from ?? driverAt, to, fixedStart: from != null);
    }
    if (driverAt == null) return;
    final next = route.advance(driverAt, clearAtEnd: leg.startsAtDriver);
    if (!identical(next, route)) emit(state.withLeg(leg, next));
  }

  /// [leg] may be fetched for these ends: no failed call yet, or a retry is
  /// left and due.
  bool _mayFetch(RouteLeg leg, GeoPoint to, GeoPoint? from) {
    final failed = _failures[leg];
    if (failed == null || failed.to != to || failed.from != from) return true;
    return failed.count <= TrackingConstants.maxRouteRetries &&
        _now().difference(failed.at) >= TrackingConstants.routeRetryDelay;
  }

  void _countFailure(RouteLeg leg, GeoPoint to, GeoPoint? from) {
    final last = _failures[leg];
    final same = last != null && last.to == to && last.from == from;
    _failures[leg] = (
      to: to,
      from: from,
      count: same ? last.count + 1 : 1,
      at: _now(),
    );
  }

  /// Fetches [leg] from [from] to [to] unless it is cached for those ends.
  /// A new end drops the old line first. With [fixedStart]
  /// the route remembers [from] (the pickup), so a moved pickup refetches.
  Future<void> _fetch(
    RouteLeg leg,
    GeoPoint? from,
    GeoPoint? to, {
    bool fixedStart = false,
  }) async {
    if (from == null || to == null || _fetching[leg] == to) return;
    final start = fixedStart ? from : null;
    final cached = state.of(leg);
    if (cached != null) {
      if (cached.fetchedFor(to, from: start)) return;
      emit(state.withLeg(leg, null));
    }
    if (!_mayFetch(leg, to, start)) return;
    _fetching[leg] = to;
    try {
      final route = await _maps.route(from, to);
      // A newer end for this leg was asked for meanwhile: this one is stale.
      if (isClosed || _fetching[leg] != to) return;
      if (route.isEmpty) {
        AppLogger.warning('No route for ${leg.name}', tag: _tag);
        _countFailure(leg, to, start);
        return;
      }
      _failures.remove(leg);
      emit(
        state.withLeg(
          leg,
          RouteProgress.start(
            route.points,
            to: to,
            from: start,
            distanceMeters: route.distanceMeters,
            durationSeconds: route.durationSeconds,
          ),
        ),
      );
    } on NoConnectionException {
      // Never reached the API: the next fix tries again.
      AppLogger.debug('No connection: route not fetched', tag: _tag);
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
      if (_fetching[leg] == to) _countFailure(leg, to, start);
    } finally {
      if (_fetching[leg] == to) _fetching.remove(leg);
    }
  }

  @override
  RideRouteState? fromJson(Map<String, dynamic> json) {
    final restored = RideRouteState(
      toPickup: RouteProgress.fromJson(json['toPickup']),
      toDropOff: RouteProgress.fromJson(json['toDropOff']),
    );
    _saved = (restored.toPickup?.points, restored.toDropOff?.points);
    return restored;
  }

  /// Written only when a route changes (null skips the write).
  @override
  Map<String, dynamic>? toJson(RideRouteState state) {
    final routes = (state.toPickup?.points, state.toDropOff?.points);
    if (identical(routes.$1, _saved.$1) && identical(routes.$2, _saved.$2)) {
      return null;
    }
    _saved = routes;
    return {
      'toPickup': state.toPickup?.toJson(),
      'toDropOff': state.toDropOff?.toJson(),
    };
  }
}
