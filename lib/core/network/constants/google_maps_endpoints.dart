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

  /// Required by a key restricted to Android / iOS apps on REST calls (the
  /// Maps SDK sends them itself; Dio doesn't).
  static const String androidPackageHeader = 'X-Android-Package';
  static const String androidCertHeader = 'X-Android-Cert';
  static const String iosBundleHeader = 'X-Ios-Bundle-Identifier';
  static const String keyParam = 'key';
  static const String placeFields = 'displayName,formattedAddress,location';
  static const String routeFields =
      'routes.polyline.encodedPolyline,routes.distanceMeters,routes.duration';
  static const String travelModeDrive = 'DRIVE';

  /// Full-detail route line: the default (`OVERVIEW`) is simplified and cuts
  /// across corners and buildings at street zoom.
  static const String polylineQualityHigh = 'HIGH_QUALITY';

  /// Search bias radius around the pickup, in metres.
  static const double searchBiasRadius = 30000;
}
