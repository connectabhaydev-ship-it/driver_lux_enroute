import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/maps_service/maps_service.dart';

part 'ride_route_state.dart';

/// The driving route between a ride's pickup and drop-off, cached per ride
/// ([id]) with the ends it was fetched for, so Ride Details fetches it once
/// and a new destination (push) fetches it again.
class RideRouteCubit extends HydratedCubit<RideRouteState> {
  RideRouteCubit({required this.rideId, required BaseMapsService mapsService})
    : _maps = mapsService,
      super(const RideRouteState());

  final String rideId;
  final BaseMapsService _maps;

  static const _tag = 'RideRoute';

  @override
  String get id => rideId;

  /// Fetches the route unless the cached one has the same ends; a new end
  /// clears the old line first. A failure keeps the pins only.
  Future<void> load(GeoPoint? pickup, GeoPoint? dropOff) async {
    if (pickup == null || dropOff == null) return;
    if (state.points.isNotEmpty && state.connects(pickup, dropOff)) return;
    if (state.points.isNotEmpty) emit(const RideRouteState());
    try {
      final points = await _maps.route(pickup, dropOff);
      if (!isClosed) {
        emit(RideRouteState(points: points, from: pickup, to: dropOff));
      }
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
    }
  }

  @override
  RideRouteState? fromJson(Map<String, dynamic> json) {
    final points = json['route'];
    if (points is! List) return null;
    try {
      GeoPoint? end(Object? value) => value is Map
          ? GeoPoint.fromJson(Map<String, dynamic>.from(value))
          : null;
      return RideRouteState(
        points: [
          for (final p in points)
            GeoPoint.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
        from: end(json['from']),
        to: end(json['to']),
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(RideRouteState state) => {
    'route': [for (final p in state.points) p.toJson()],
    'from': state.from?.toJson(),
    'to': state.to?.toJson(),
  };
}
