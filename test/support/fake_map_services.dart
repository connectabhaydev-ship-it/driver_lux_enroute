import 'package:driver_lux_enroute/core/services/location_service/base_location_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/base_maps_service.dart';
import 'package:driver_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:driver_lux_enroute/core/services/maps_service/place_suggestion.dart';

/// Location fixed at [point] (null = permission refused).
class FakeLocationService implements BaseLocationService {
  FakeLocationService({this.point = here});

  static const GeoPoint here = GeoPoint(40.75, -73.98);

  final GeoPoint? point;

  @override
  Future<GeoPoint?> currentLocation() async => point;

  @override
  Future<GeoPoint?> lastKnownLocation() async => point;

  @override
  GeoPoint? get cachedLocation => point;

  @override
  Future<bool> requestPermission() async => point != null;

  @override
  Future<bool> requestPreciseAccuracy() async => point != null;

  /// The background mode asked for last (null: never asked).
  bool? backgroundMode;

  @override
  Future<bool> setBackgroundMode({required bool enabled}) async {
    backgroundMode = enabled;
    return true;
  }

  /// One fix at [point] (none when it is null).
  @override
  Stream<GeoPoint> positions({required double distanceFilter}) =>
      Stream.fromIterable([?point]);
}

/// Answers instantly with one address, one suggestion and a 2-point route.
class FakeMapsService implements BaseMapsService {
  static const PlaceSuggestion suggestion = PlaceSuggestion(
    placeId: 'p-search',
    title: 'Times Square',
    subtitle: 'Manhattan, New York',
  );

  @override
  Future<PlaceAddress?> addressAt(GeoPoint point) async =>
      PlaceAddress(name: '203', address: 'Phase 8B, Sector 74', point: point);

  @override
  Future<List<PlaceSuggestion>> search(String query, {GeoPoint? near}) async =>
      const [suggestion];

  @override
  Future<PlaceAddress?> place(String placeId) async => PlaceAddress(
    placeId: placeId,
    name: suggestion.title,
    address: suggestion.subtitle,
    point: const GeoPoint(40.758, -73.985),
  );

  @override
  Future<List<GeoPoint>> route(GeoPoint from, GeoPoint to) async => [from, to];
}
