import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../location_service/geo_point.dart';

/// A chosen place: short [name] ("Grand Central Terminal" / "203"), full
/// [address] and its [point] on the map.
@immutable
class PlaceAddress extends Equatable {
  const PlaceAddress({
    required this.name,
    required this.address,
    required this.point,
    this.placeId,
  });

  factory PlaceAddress.fromJson(Map<String, dynamic> json) => PlaceAddress(
    name: json['name'] as String,
    address: json['address'] as String,
    point: GeoPoint.fromJson(json['point'] as Map<String, dynamic>),
    placeId: json['placeId'] as String?,
  );

  final String name;
  final String address;
  final GeoPoint point;

  /// Provider id (Google place id, saved place id); null for a map pin.
  final String? placeId;

  /// "203, Phase 8B, Sector 74" — name and address in one line.
  String get label =>
      [name, address].where((part) => part.isNotEmpty).join(', ');

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'point': point.toJson(),
    'placeId': placeId,
  };

  @override
  List<Object?> get props => [name, address, point, placeId];
}
