import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/services/location_service/geo_point.dart';

/// The driver assigned to a ride (`driverDetails`).
@immutable
class RideDriver extends Equatable {
  const RideDriver({
    this.id,
    this.fullName,
    this.mobile,
    this.email,
    this.profilePicUrl,
    this.vehicleRegistrationNumber,
    this.vehiclePlateNumber,
    this.vehicleMakerType,
    this.currentLocation,
    this.currentLocationUpdatedAt,
    this.avgRating,
  });

  /// `driverId` (also sent as `_id`).
  final String? id;
  final String? fullName;
  final String? mobile;
  final String? email;
  final String? profilePicUrl;
  final String? vehicleRegistrationNumber;
  final String? vehiclePlateNumber;
  final String? vehicleMakerType;
  final GeoPoint? currentLocation;
  final DateTime? currentLocationUpdatedAt;
  final num? avgRating;

  @override
  List<Object?> get props => [
    id,
    fullName,
    mobile,
    email,
    profilePicUrl,
    vehicleRegistrationNumber,
    vehiclePlateNumber,
    vehicleMakerType,
    currentLocation,
    currentLocationUpdatedAt,
    avgRating,
  ];
}
