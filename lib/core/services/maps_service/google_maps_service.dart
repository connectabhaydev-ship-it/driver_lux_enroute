import 'package:flutter/foundation.dart';

import '../../../config/env/environment_config.dart';
import '../../network/constants/google_maps_endpoints.dart';
import '../../network/dio/api_service.dart';
import '../../utils/polyline_utils.dart';
import '../app_info_service/base_app_info_service.dart';
import '../location_service/geo_point.dart';
import 'base_maps_service.dart';
import 'driving_route.dart';
import 'models/models.dart';
import 'place_address.dart';
import 'place_suggestion.dart';

/// [BaseMapsService] on Google Maps Platform: Geocoding API (pin → address),
/// Places API (New) (search, details) and Routes API (driving path).
///
/// Uses its own [ApiService] without our auth token (see
/// `injection_container.dart`), so the session token never goes to Google.
class GoogleMapsService implements BaseMapsService {
  GoogleMapsService(this._api, this._appInfo);

  final ApiService _api;
  final BaseAppInfoService _appInfo;

  String get _key => EnvironmentConfig.instance.googleMapsApiKey;

  Map<String, dynamic> _headers([String? fieldMask]) => {
    GoogleMapsEndpoints.apiKeyHeader: _key,
    GoogleMapsEndpoints.fieldMaskHeader: ?fieldMask,
    ..._appHeaders,
  };

  /// The keys are restricted to the app (package + signing cert on Android,
  /// bundle ID on iOS); Google checks these headers on REST calls.
  Map<String, String> get _appHeaders => switch (defaultTargetPlatform) {
    TargetPlatform.android => {
      GoogleMapsEndpoints.androidPackageHeader: _appInfo.packageName,
      GoogleMapsEndpoints.androidCertHeader: ?_appInfo.androidCertSha1,
    },
    TargetPlatform.iOS => {
      GoogleMapsEndpoints.iosBundleHeader: _appInfo.packageName,
    },
    _ => const {},
  };

  /// The last pin → address answer, so reopening a screen on the same spot
  /// (e.g. the booking pickup) doesn't call the Geocoding API again.
  (GeoPoint, PlaceAddress?)? _lastAddress;

  @override
  Future<PlaceAddress?> addressAt(GeoPoint point) async {
    final last = _lastAddress;
    if (last != null && last.$1 == point) return last.$2;
    final address = await _geocode(point);
    _lastAddress = (point, address);
    return address;
  }

  Future<PlaceAddress?> _geocode(GeoPoint point) async {
    final json = await _api.getApiService(
      url: GoogleMapsEndpoints.geocode,
      headers: _appHeaders,
      queryParams: {
        'latlng': '${point.latitude},${point.longitude}',
        GoogleMapsEndpoints.keyParam: _key,
      },
    );
    final results = (json as Map<String, dynamic>)['results'] as List? ?? [];
    if (results.isEmpty) return null;
    final full =
        (results.first as Map<String, dynamic>)['formatted_address'] as String;
    // "203, Phase 8B, Sector 74, …" → name "203", address = the rest.
    final comma = full.indexOf(',');
    return PlaceAddress(
      name: comma < 0 ? full : full.substring(0, comma).trim(),
      address: comma < 0 ? full : full.substring(comma + 1).trim(),
      point: point,
    );
  }

  @override
  Future<List<PlaceSuggestion>> search(String query, {GeoPoint? near}) async {
    final json = await _api.postApiService(
      url: GoogleMapsEndpoints.autocomplete,
      headers: _headers(),
      body: PlaceAutocompleteRequestModel(input: query, near: near).toJson(),
    );
    final suggestions =
        (json as Map<String, dynamic>)['suggestions'] as List? ?? [];
    return [
      for (final item in suggestions.cast<Map<String, dynamic>>())
        if (item['placePrediction'] case final Map<String, dynamic> p)
          PlaceSuggestion(
            placeId: p['placeId'] as String,
            title: _text(p, 'mainText'),
            subtitle: _text(p, 'secondaryText'),
          ),
    ];
  }

  static String _text(Map<String, dynamic> prediction, String part) {
    final format = prediction['structuredFormat'] as Map<String, dynamic>?;
    final text = format?[part] as Map<String, dynamic>?;
    return text?['text'] as String? ?? '';
  }

  @override
  Future<PlaceAddress?> place(String placeId) async {
    final json = await _api.getApiService(
      url: GoogleMapsEndpoints.placeDetails(placeId),
      headers: _headers(GoogleMapsEndpoints.placeFields),
    ) as Map<String, dynamic>;
    final location = json['location'] as Map<String, dynamic>?;
    if (location == null) return null;
    final name = json['displayName'] as Map<String, dynamic>?;
    return PlaceAddress(
      name: name?['text'] as String? ?? '',
      address: json['formattedAddress'] as String? ?? '',
      point: GeoPoint.fromJson(location),
      placeId: placeId,
    );
  }

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    final json = await _api.postApiService(
      url: GoogleMapsEndpoints.computeRoutes,
      headers: _headers(GoogleMapsEndpoints.routeFields),
      body: ComputeRouteRequestModel(origin: from, destination: to).toJson(),
    );
    final routes = (json as Map<String, dynamic>)['routes'] as List? ?? [];
    if (routes.isEmpty) return DrivingRoute.none;
    final first = routes.first as Map<String, dynamic>;
    final polyline = first['polyline'] as Map<String, dynamic>?;
    final encoded = polyline?['encodedPolyline'] as String?;
    if (encoded == null) return DrivingRoute.none;
    // `duration` is a protobuf Duration string, e.g. "1234s".
    final duration = first['duration'] as String?;
    return DrivingRoute(
      points: PolylineUtils.decode(encoded),
      distanceMeters: first['distanceMeters'] as num? ?? 0,
      durationSeconds:
          double.tryParse(duration?.replaceAll('s', '') ?? '')?.round() ?? 0,
    );
  }
}
