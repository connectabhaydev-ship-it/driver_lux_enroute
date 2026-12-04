import 'package:meta/meta.dart';

/// Google Maps Platform web APIs used by `GoogleMapsService`. The key comes
/// from `EnvironmentConfig.instance.googleMapsApiKey`.
@immutable
abstract final class GoogleMapsEndpoints {
  const GoogleMapsEndpoints._();

  // ── Geocoding API ──
  static const String geocode =
      'https://maps.googleapis.com/maps/api/geocode/json';

  // ── Places API (New) ──
  static const String autocomplete =
      'https://places.googleapis.com/v1/places:autocomplete';
  static String placeDetails(String placeId) =>
      'https://places.googleapis.com/v1/places/$placeId';

  // ── Routes API ──
  static const String computeRoutes =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  // ── Request values ──
  static const String apiKeyHeader = 'X-Goog-Api-Key';
  static const String fieldMaskHeader = 'X-Goog-FieldMask';
  static const String keyParam = 'key';
  static const String placeFields = 'displayName,formattedAddress,location';
  static const String routeFields = 'routes.polyline.encodedPolyline';
  static const String travelModeDrive = 'DRIVE';

  /// Search bias radius around the pickup, in metres.
  static const double searchBiasRadius = 30000;
}
