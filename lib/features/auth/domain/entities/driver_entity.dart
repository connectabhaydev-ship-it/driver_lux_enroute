import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';

/// The signed-in driver (`data` of the driver login / profile responses).
@immutable
class DriverEntity extends Equatable {
  const DriverEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.mobile,
    this.status,
    this.documents = const {},
    this.vehicle = const DriverVehicleEntity(),
    this.currentLocation,
    this.version,
    this.createdAt,
    this.insertedAt,
  });

  /// `driverId` (falls back to `_id`).
  final String id;
  final String fullName;
  final String email;

  /// With country code.
  final String? mobile;

  /// Account status (`active` once an admin approves). Raw: the API doc
  /// lists no other values.
  final String? status;

  /// Uploaded image URLs (profile photo + documents); missing = none.
  final Map<DriverDocument, String> documents;
  final DriverVehicleEntity vehicle;
  final GeoPoint? currentLocation;

  /// App version sent at sign-up / login.
  final String? version;
  final DateTime? createdAt;
  final DateTime? insertedAt;

  /// Photo URL; null when the driver has none.
  String? get profilePic => documents[DriverDocument.profilePic];

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    mobile,
    status,
    documents,
    vehicle,
    currentLocation,
    version,
    createdAt,
    insertedAt,
  ];
}

/// The driver's vehicle and permits. Expiry dates stay as the API's
/// `MM-DD-YYYY` strings until a screen shows them.
@immutable
class DriverVehicleEntity extends Equatable {
  const DriverVehicleEntity({
    this.type,
    this.name,
    this.imageUrl,
    this.makerType,
    this.plateNumber,
    this.registrationNumber,
    this.registrationExpiry,
    this.insuranceExpiry,
    this.drivingLicenseExpiry,
    this.hasAirportPermit = false,
    this.airportPermitUrl,
  });

  final VehicleType? type;
  final String? name;
  final String? imageUrl;
  final String? makerType;
  final String? plateNumber;
  final String? registrationNumber;
  final String? registrationExpiry;
  final String? insuranceExpiry;
  final String? drivingLicenseExpiry;

  /// `isAirportImage`.
  final bool hasAirportPermit;

  /// `airportImage`.
  final String? airportPermitUrl;

  @override
  List<Object?> get props => [
    type,
    name,
    imageUrl,
    makerType,
    plateNumber,
    registrationNumber,
    registrationExpiry,
    insuranceExpiry,
    drivingLicenseExpiry,
    hasAirportPermit,
    airportPermitUrl,
  ];
}
