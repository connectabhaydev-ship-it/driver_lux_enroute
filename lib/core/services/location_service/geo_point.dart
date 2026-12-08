import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A latitude / longitude pair. Our own type, so features never depend on a
/// maps or location package.
@immutable
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
    (json['latitude'] as num).toDouble(),
    (json['longitude'] as num).toDouble(),
  );

  /// The API's `{lat, lng}` form; null when either is missing.
  static GeoPoint? fromLatLng(Object? json) {
    if (json is! Map) return null;
    final (lat, lng) = (json['lat'], json['lng']);
    return lat is num && lng is num
        ? GeoPoint(lat.toDouble(), lng.toDouble())
        : null;
  }

  final double latitude;
  final double longitude;

  /// The API's `{lat, lng}` form (what [GeoPoint.fromLatLng] reads).
  Map<String, double> toLatLng() => {'lat': latitude, 'lng': longitude};

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  List<Object?> get props => [latitude, longitude];
}
