import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/location_service/base_location_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/location_service/location_fix.dart';
import 'package:driver_lux_enroute/core/services/maps_service/base_maps_service.dart';
import 'package:driver_lux_enroute/core/services/maps_service/driving_route.dart';
import 'package:driver_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:driver_lux_enroute/core/services/maps_service/place_suggestion.dart';
import 'package:driver_lux_enroute/core/services/realtime_service/base_location_sharing.dart';

/// Location fixed at [point] (null = permission refused).
class FakeLocationService implements BaseLocationService {
  FakeLocationService({this.point = here});

  static const GeoPoint here = GeoPoint(40.75, -73.98);

  GeoPoint? point;

  @override
  Future<GeoPoint?> currentLocation() async => point;

  @override
  Future<GeoPoint?> lastKnownLocation() async => point;

  @override
  GeoPoint? get cachedLocation => point;

  /// The time every fix reports.
  static final DateTime recordedAt = DateTime(2026);

  LocationFix? get _fix => point == null
      ? null
      : LocationFix(
          point: point!,
          recordedAt: recordedAt,
          heading: 87.5,
          speed: 12.4,
          accuracy: 8,
        );

  @override
  LocationFix? get cachedFix => _fix;

  /// Fixes read with [readFix].
  int reads = 0;

  @override
  Future<LocationFix?> readFix() async {
    reads++;
    return _fix;
  }

  /// Calls of [requestPermission].
  int permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return point != null;
  }

  /// What [access] answers (by default from [point]); a [prompt] moves it to
  /// [afterPrompt].
  PermissionAccess? _access;

  PermissionAccess get accessNow =>
      _access ??
      (point == null ? PermissionAccess.askable : PermissionAccess.granted);

  set accessNow(PermissionAccess access) => _access = access;

  PermissionAccess afterPrompt = PermissionAccess.granted;
  int prompts = 0;

  @override
  Future<PermissionAccess> access() async => accessNow;

  @override
  Future<PermissionAccess> prompt() async {
    prompts++;
    return accessNow = afterPrompt;
  }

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

  @override
  Stream<LocationFix> fixes({required double distanceFilter}) =>
      Stream.fromIterable([?_fix]);
}

/// Records the ride the shared location is linked to.
class FakeLocationSharing implements BaseLocationSharing {
  @override
  String bookingId = '';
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
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async =>
      DrivingRoute(points: [from, to]);
}
